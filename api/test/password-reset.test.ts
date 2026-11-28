import { describe, it, expect, beforeAll, afterAll, beforeEach } from 'vitest';
import request from 'supertest';
import { MongoMemoryServer } from 'mongodb-memory-server';
import mongoose from 'mongoose';
import { createApp } from '../src/app.js';
import { mailer } from '../src/core/mail/mailer.js';
import { PasswordReset } from '../src/modules/auth/auth.model.js';

let mongod: MongoMemoryServer;
const app = createApp();
const EMAIL = 'oubli@test.bf';

function lastCodeSentTo(email: string): string {
  const mail = [...mailer.sent].reverse().find((m) => m.to === email);
  const match = mail?.text.match(/\b(\d{6})\b/);
  if (!match) throw new Error(`No code emailed to ${email}`);
  return match[1];
}

async function requestCode(): Promise<string> {
  await PasswordReset.deleteMany({}); // bypass the resend delay between tests
  const res = await request(app).post('/api/auth/forgot-password').send({ email: EMAIL });
  expect(res.status).toBe(200);
  return lastCodeSentTo(EMAIL);
}

beforeAll(async () => {
  mongod = await MongoMemoryServer.create({ instance: { launchTimeout: 60000 } });
  await mongoose.connect(mongod.getUri());
  await request(app)
    .post('/api/auth/register')
    .send({ email: EMAIL, fullName: 'Awa Oubli', password: 'Ancien123!', role: 'client' });
}, 90000);

afterAll(async () => {
  await mongoose.disconnect();
  await mongod?.stop();
});

beforeEach(() => {
  mailer.sent.length = 0;
});

describe('Mot de passe oublié (code OTP par email)', () => {
  it('envoie un code à 6 chiffres sur l\'email du compte, sans stocker le code en clair', async () => {
    const code = await requestCode();
    expect(code).toMatch(/^\d{6}$/);
    expect(mailer.sent).toHaveLength(1);
    expect(mailer.sent[0].to).toBe(EMAIL);
    const stored = await PasswordReset.findOne({});
    expect(stored?.codeHash).toBeDefined();
    expect(stored?.codeHash).not.toContain(code);
  });

  it('répond pareil pour un email inconnu et n\'envoie rien (pas d\'énumération)', async () => {
    const res = await request(app).post('/api/auth/forgot-password').send({ email: 'inconnu@test.bf' });
    expect(res.status).toBe(200);
    expect(mailer.sent).toHaveLength(0);
  });

  it('n\'envoie pas un second code dans la minute', async () => {
    await requestCode();
    const res = await request(app).post('/api/auth/forgot-password').send({ email: EMAIL });
    expect(res.status).toBe(200);
    expect(mailer.sent).toHaveLength(1);
  });

  it('valide le bon code et refuse un mauvais code', async () => {
    const code = await requestCode();
    const wrong = code === '000000' ? '111111' : '000000';

    const bad = await request(app).post('/api/auth/verify-reset-code').send({ email: EMAIL, code: wrong });
    expect(bad.status).toBe(400);
    expect(bad.body.error.code).toBe('INVALID_RESET_CODE');

    const ok = await request(app).post('/api/auth/verify-reset-code').send({ email: EMAIL, code });
    expect(ok.status).toBe(200);
    expect(ok.body.data.valid).toBe(true);
  });

  it('détruit le code après 5 tentatives erronées', async () => {
    const code = await requestCode();
    const wrong = code === '000000' ? '111111' : '000000';
    let last;
    for (let i = 0; i < 5; i++) {
      last = await request(app).post('/api/auth/verify-reset-code').send({ email: EMAIL, code: wrong });
    }
    expect(last!.body.error.code).toBe('RESET_CODE_ATTEMPTS_EXCEEDED');

    const after = await request(app).post('/api/auth/verify-reset-code').send({ email: EMAIL, code });
    expect(after.status).toBe(400);
  });

  it('réinitialise le mot de passe, ferme les sessions et le code n\'est utilisable qu\'une fois', async () => {
    const login = await request(app).post('/api/auth/login').send({ email: EMAIL, password: 'Ancien123!' });
    const oldRefresh = login.body.data.tokens.refreshToken;

    const code = await requestCode();
    const res = await request(app)
      .post('/api/auth/reset-password')
      .send({ email: EMAIL, code, newPassword: 'Nouveau123!' });
    expect(res.status).toBe(200);

    const reuse = await request(app)
      .post('/api/auth/reset-password')
      .send({ email: EMAIL, code, newPassword: 'Autre123!' });
    expect(reuse.status).toBe(400);

    expect((await request(app).post('/api/auth/login').send({ email: EMAIL, password: 'Ancien123!' })).status).toBe(401);
    expect((await request(app).post('/api/auth/login').send({ email: EMAIL, password: 'Nouveau123!' })).status).toBe(200);
    expect((await request(app).post('/api/auth/refresh').send({ refreshToken: oldRefresh })).status).toBe(401);
    expect(mailer.sent.some((m) => m.subject.includes('a été modifié'))).toBe(true);
  });

  it('valide le format des entrées (422)', async () => {
    const res = await request(app)
      .post('/api/auth/reset-password')
      .send({ email: EMAIL, code: '12ab', newPassword: '1' });
    expect(res.status).toBe(422);
  });
});
