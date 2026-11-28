import nodemailer, { type Transporter } from 'nodemailer';
import { env } from '../../config/env.js';

export interface MailMessage {
  to: string;
  subject: string;
  text: string;
  html?: string;
}

/**
 * Sends transactional emails over SMTP.
 * - SMTP_HOST set: real delivery (Gmail, Brevo, Mailpit in Docker, ...).
 * - test env: messages are kept in memory (`mailer.sent`) for assertions.
 * - otherwise: the message is written to the server log, never delivered.
 */
class Mailer {
  private transporter?: Transporter;
  /** Messages captured in the test environment. */
  public readonly sent: MailMessage[] = [];

  private getTransporter(): Transporter | undefined {
    if (!env.SMTP_HOST) return undefined;
    this.transporter ??= nodemailer.createTransport({
      host: env.SMTP_HOST,
      port: env.SMTP_PORT,
      secure: env.SMTP_SECURE,
      auth: env.SMTP_USER ? { user: env.SMTP_USER, pass: env.SMTP_PASS } : undefined,
    });
    return this.transporter;
  }

  public async send(message: MailMessage): Promise<void> {
    if (env.NODE_ENV === 'test') {
      this.sent.push(message);
      return;
    }
    const transporter = this.getTransporter();
    if (!transporter) {
      if (env.NODE_ENV === 'production') {
        // Never write secrets (OTP codes) to production logs.
        console.error(`✉️  SMTP non configuré — email "${message.subject}" non envoyé.`);
      } else {
        console.warn(`✉️  [DEV] SMTP non configuré — email pour ${message.to}:\n${message.text}`);
      }
      return;
    }
    await transporter.sendMail({ from: env.MAIL_FROM, ...message });
  }
}

export const mailer = new Mailer();
