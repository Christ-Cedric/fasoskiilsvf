import bcrypt from 'bcryptjs';
import crypto from 'crypto';
import { User, RefreshToken, PasswordReset, type IUser, type IPasswordReset } from './auth.model.js';
import { env } from '../../config/env.js';
import { mailer } from '../../core/mail/mailer.js';
import { AppError, BadRequestError } from '../../core/errors/app-error.js';
import type { ForgotPasswordInput, ResetPasswordInput, VerifyResetCodeInput } from './auth.schema.js';

/** Wrong guesses allowed for one code before it is destroyed. */
export const MAX_RESET_CODE_ATTEMPTS = 5;
/** Minimum delay between two codes sent to the same account. */
export const RESET_CODE_RESEND_DELAY_MS = 60 * 1000;

const INVALID_CODE_MESSAGE = 'Code invalide ou expiré';

/**
 * Forgotten password flow by one-time code (OTP) sent to the account's email:
 * 1. requestReset  -> 6-digit code emailed, valid PASSWORD_RESET_CODE_TTL_MINUTES
 * 2. verifyCode    -> optional check before asking for the new password
 * 3. resetPassword -> new password saved, every session revoked
 *
 * The response of step 1 never reveals whether the email exists.
 */
export class PasswordResetService {
  private hashCode(userId: string, code: string): string {
    return crypto.createHmac('sha256', env.JWT_ACCESS_SECRET).update(`${userId}:${code}`).digest('hex');
  }

  private generateCode(): string {
    return crypto.randomInt(0, 1_000_000).toString().padStart(6, '0');
  }

  public async requestReset({ email }: ForgotPasswordInput): Promise<void> {
    const user = await User.findOne({ email: email.toLowerCase() });
    if (!user) return; // Same response as for an existing account (no enumeration).

    const previous = await PasswordReset.findOne({ userId: user._id });
    if (previous && Date.now() - previous.createdAt.getTime() < RESET_CODE_RESEND_DELAY_MS) {
      return; // A code was just sent: do not flood the mailbox.
    }

    const code = this.generateCode();
    const ttl = env.PASSWORD_RESET_CODE_TTL_MINUTES;
    await PasswordReset.deleteMany({ userId: user._id });
    await PasswordReset.create({
      userId: user._id,
      codeHash: this.hashCode(user._id.toString(), code),
      expiresAt: new Date(Date.now() + ttl * 60 * 1000),
    });

    try {
      await mailer.send({
        to: user.email,
        subject: `${code} est votre code de réinitialisation FasoSkills`,
        text:
          `Bonjour ${user.fullName},\n\n` +
          `Votre code de réinitialisation du mot de passe FasoSkills est : ${code}\n\n` +
          `Ce code est valable ${ttl} minutes. Ne le communiquez à personne.\n` +
          `Si vous n'êtes pas à l'origine de cette demande, ignorez cet email : votre mot de passe reste inchangé.\n\n` +
          `L'équipe FasoSkills`,
        html: resetCodeHtml(user.fullName, code, ttl),
      });
    } catch (err) {
      await PasswordReset.deleteMany({ userId: user._id });
      console.error('Password reset email failed:', err);
      throw new AppError(503, 'EMAIL_DELIVERY_FAILED', "L'email n'a pas pu être envoyé. Réessayez plus tard.");
    }
  }

  /** Checks the code; every wrong guess counts towards MAX_RESET_CODE_ATTEMPTS. */
  private async checkCode({ email, code }: VerifyResetCodeInput): Promise<{ user: IUser; reset: IPasswordReset }> {
    const user = await User.findOne({ email: email.toLowerCase() });
    const reset = user ? await PasswordReset.findOne({ userId: user._id }) : null;
    if (!user || !reset || reset.expiresAt.getTime() < Date.now()) {
      throw new BadRequestError(INVALID_CODE_MESSAGE, 'INVALID_RESET_CODE');
    }

    const expected = Buffer.from(reset.codeHash, 'hex');
    const actual = Buffer.from(this.hashCode(user._id.toString(), code), 'hex');
    if (expected.length !== actual.length || !crypto.timingSafeEqual(expected, actual)) {
      reset.attempts += 1;
      if (reset.attempts >= MAX_RESET_CODE_ATTEMPTS) {
        await reset.deleteOne();
        throw new BadRequestError(
          'Trop de tentatives. Demandez un nouveau code.',
          'RESET_CODE_ATTEMPTS_EXCEEDED'
        );
      }
      await reset.save();
      throw new BadRequestError(INVALID_CODE_MESSAGE, 'INVALID_RESET_CODE');
    }
    return { user, reset };
  }

  public async verifyCode(input: VerifyResetCodeInput): Promise<void> {
    await this.checkCode(input);
  }

  public async resetPassword(input: ResetPasswordInput): Promise<void> {
    const { user, reset } = await this.checkCode(input);

    user.passwordHash = await bcrypt.hash(input.newPassword, await bcrypt.genSalt(10));
    await user.save();
    await reset.deleteOne(); // One-time code.
    // Sign out every session: whoever had the old password loses access.
    await RefreshToken.updateMany({ userId: user._id, isRevoked: false }, { isRevoked: true });

    mailer
      .send({
        to: user.email,
        subject: 'Votre mot de passe FasoSkills a été modifié',
        text:
          `Bonjour ${user.fullName},\n\n` +
          `Le mot de passe de votre compte FasoSkills vient d'être réinitialisé et toutes vos sessions ont été fermées.\n` +
          `Si vous n'êtes pas à l'origine de ce changement, contactez immédiatement le support FasoSkills.\n\n` +
          `L'équipe FasoSkills`,
      })
      .catch((err) => console.error('Password changed notification failed:', err));
  }
}

function escapeHtml(value: string): string {
  return value.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
}

function resetCodeHtml(fullName: string, code: string, ttl: number): string {
  return `<!doctype html>
<html lang="fr"><body style="margin:0;background:#f8fafc;font-family:Arial,Helvetica,sans-serif;color:#1e293b">
  <div style="max-width:480px;margin:32px auto;background:#fff;border:1px solid #e2e8f0;border-radius:16px;padding:32px">
    <h1 style="margin:0 0 16px;font-size:22px;color:#4f46e5">FasoSkills</h1>
    <p>Bonjour ${escapeHtml(fullName)},</p>
    <p>Voici votre code pour réinitialiser votre mot de passe :</p>
    <p style="font-size:34px;font-weight:bold;letter-spacing:8px;text-align:center;background:#eef2ff;border-radius:12px;padding:16px;margin:24px 0">${code}</p>
    <p>Ce code est valable <strong>${ttl} minutes</strong>. Ne le communiquez à personne, l'équipe FasoSkills ne vous le demandera jamais.</p>
    <p style="color:#64748b;font-size:13px">Si vous n'êtes pas à l'origine de cette demande, ignorez cet email : votre mot de passe reste inchangé.</p>
  </div>
</body></html>`;
}

export const passwordResetService = new PasswordResetService();
