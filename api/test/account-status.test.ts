import { describe, it, expect, beforeAll, afterAll } from 'vitest';
import request from 'supertest';
import { MongoMemoryServer } from 'mongodb-memory-server';
import mongoose from 'mongoose';
import bcrypt from 'bcryptjs';
import { createApp } from '../src/app.js';
import { User } from '../src/modules/auth/auth.model.js';
import { PlatformSettings } from '../src/modules/admin/settings.model.js';

let mongod: MongoMemoryServer;
const app = createApp();
const PASSWORD = 'Password123!';
let superAdminToken: string;

async function login(email: string) {
  return request(app).post('/api/auth/login').send({ email, password: PASSWORD });
}

beforeAll(async () => {
  mongod = await MongoMemoryServer.create({ instance: { launchTimeout: 60000 } });
  await mongoose.connect(mongod.getUri());
  const passwordHash = await bcrypt.hash(PASSWORD, 10);
  await User.create({
    email: 'root@test.bf',
    fullName: 'Super Admin',
    passwordHash,
    role: 'admin',
    adminRole: 'SUPER_ADMIN',
    permissions: ['*'],
    isVerified: true,
  });
  await User.create({ email: 'client@test.bf', fullName: 'Client Test', passwordHash, role: 'client', isVerified: true });
  superAdminToken = (await login('root@test.bf')).body.data.tokens.accessToken;
}, 90000);

afterAll(async () => {
  await mongoose.disconnect();
  await mongod?.stop();
});

describe('Statut des comptes et paramètres de la plateforme', () => {
  it('un compte suspendu ne peut plus se connecter ni rafraîchir ses jetons', async () => {
    const session = await login('client@test.bf');
    expect(session.status).toBe(200);
    const refreshToken = session.body.data.tokens.refreshToken;
    const client = await User.findOne({ email: 'client@test.bf' });

    const suspend = await request(app)
      .post(`/api/admin/users/${client!._id}/suspend`)
      .set('Authorization', `Bearer ${superAdminToken}`)
      .send({ suspended: true, reason: 'Test' });
    expect(suspend.status).toBe(200);

    const denied = await login('client@test.bf');
    expect(denied.status).toBe(403);
    expect(denied.body.error.code).toBe('FORBIDDEN');

    const refresh = await request(app).post('/api/auth/refresh').send({ refreshToken });
    expect(refresh.status).toBe(401);

    await request(app)
      .post(`/api/admin/users/${client!._id}/suspend`)
      .set('Authorization', `Bearer ${superAdminToken}`)
      .send({ suspended: false });
    expect((await login('client@test.bf')).status).toBe(200);
  });

  it('les inscriptions fermées bloquent la création de compte', async () => {
    await PlatformSettings.deleteMany({});
    const close = await request(app)
      .put('/api/admin/settings')
      .set('Authorization', `Bearer ${superAdminToken}`)
      .send({ registrationOpen: false });
    expect(close.status).toBe(200);

    const res = await request(app)
      .post('/api/auth/register')
      .send({ email: 'nouveau@test.bf', fullName: 'Nouveau', password: PASSWORD, role: 'client' });
    expect(res.status).toBe(403);

    await PlatformSettings.updateMany({}, { registrationOpen: true });
    const ok = await request(app)
      .post('/api/auth/register')
      .send({ email: 'nouveau@test.bf', fullName: 'Nouveau', password: PASSWORD, role: 'client' });
    expect(ok.status).toBe(201);
  });

  it('le mode maintenance bloque les clients mais pas les administrateurs', async () => {
    await PlatformSettings.updateMany({}, { maintenanceMode: true });

    const client = await login('client@test.bf');
    expect(client.status).toBe(503);
    expect(client.body.error.code).toBe('MAINTENANCE');

    expect((await login('root@test.bf')).status).toBe(200);

    await PlatformSettings.updateMany({}, { maintenanceMode: false });
    expect((await login('client@test.bf')).status).toBe(200);
  });
});
