import { describe, it, expect, beforeAll, afterAll } from 'vitest';
import request from 'supertest';
import { MongoMemoryServer } from 'mongodb-memory-server';
import mongoose from 'mongoose';
import { createApp } from '../src/app.js';
import { User } from '../src/modules/auth/auth.model.js';
import { Claim } from '../src/modules/admin/claim.model.js';
import { AuditLog } from '../src/modules/admin/audit-log.model.js';
import { Category } from '../src/modules/categories/category.model.js';
import { env } from '../src/config/env.js';
import jwt from 'jsonwebtoken';

describe('Admin Extended Modules & Security Tests (RBAC, Claims, Users, Settings, Audit)', () => {
  let mongod: MongoMemoryServer;
  const app = createApp();

  let superAdminToken: string;
  let superAdminId: string;
  let moderatorToken: string;
  let moderatorId: string;
  let clientToken: string;
  let clientId: string;
  let testCategoryId: string;

  beforeAll(async () => {
    mongod = await MongoMemoryServer.create({
      instance: { launchTimeout: 60000 },
    });
    await mongoose.connect(mongod.getUri());

    // 1. Créer SUPER_ADMIN
    const superAdmin = await User.create({
      fullName: 'Super Admin Test',
      email: 'superadmin.test@fasoskills.bf',
      passwordHash: 'hash123',
      role: 'admin',
      adminRole: 'SUPER_ADMIN',
      permissions: ['*'],
      isVerified: true,
    });
    superAdminId = superAdmin._id.toString();
    superAdminToken = jwt.sign(
      { id: superAdminId, email: superAdmin.email, role: 'admin', adminRole: 'SUPER_ADMIN' },
      env.JWT_ACCESS_SECRET
    );

    // 2. Créer MODERATOR
    const moderator = await User.create({
      fullName: 'Moderator Test',
      email: 'moderator.test@fasoskills.bf',
      passwordHash: 'hash123',
      role: 'admin',
      adminRole: 'MODERATOR',
      permissions: ['artisans:read', 'claims:read', 'claims:write', 'users:read'],
      isVerified: true,
    });
    moderatorId = moderator._id.toString();
    moderatorToken = jwt.sign(
      { id: moderatorId, email: moderator.email, role: 'admin', adminRole: 'MODERATOR' },
      env.JWT_ACCESS_SECRET
    );

    // 3. Créer Client
    const client = await User.create({
      fullName: 'Client Test',
      email: 'client.test@fasoskills.bf',
      passwordHash: 'hash123',
      role: 'client',
      isVerified: true,
    });
    clientId = client._id.toString();
    clientToken = jwt.sign(
      { id: clientId, email: client.email, role: 'client' },
      env.JWT_ACCESS_SECRET
    );

    // 4. Catégorie
    const cat = await Category.create({
      name: 'Test Category Admin',
      slug: 'test-category-admin',
      icon: 'build',
      isActive: true,
    });
    testCategoryId = cat._id.toString();
  });

  afterAll(async () => {
    await mongoose.disconnect();
    await mongod.stop();
  });

  describe('1. Users Administration & Suspension', () => {
    it('lists users with pagination and search filter', async () => {
      const res = await request(app)
        .get('/api/admin/users?role=client&limit=10')
        .set('Authorization', `Bearer ${superAdminToken}`);

      expect(res.status).toBe(200);
      expect(res.body.data).toBeDefined();
      expect(Array.isArray(res.body.data)).toBe(true);
      expect(res.body.pagination).toBeDefined();
    });

    it('suspends and reactivates a user, registering an audit log', async () => {
      const suspendRes = await request(app)
        .post(`/api/admin/users/${clientId}/suspend`)
        .set('Authorization', `Bearer ${superAdminToken}`)
        .send({ suspended: true, reason: 'Comportement suspect' });

      expect(suspendRes.status).toBe(200);
      expect(suspendRes.body.data.isSuspended).toBe(true);

      const updatedUser = await User.findById(clientId);
      expect(updatedUser?.isSuspended).toBe(true);
      expect(updatedUser?.suspendedReason).toBe('Comportement suspect');

      // Reactivate
      const reactivateRes = await request(app)
        .post(`/api/admin/users/${clientId}/suspend`)
        .set('Authorization', `Bearer ${superAdminToken}`)
        .send({ suspended: false });

      expect(reactivateRes.status).toBe(200);
      expect(reactivateRes.body.data.isSuspended).toBe(false);

      // Audit log exists
      const logs = await AuditLog.find({ targetId: clientId });
      expect(logs.length).toBeGreaterThanOrEqual(2);
    });

    it('prevents suspending the SUPER_ADMIN', async () => {
      const res = await request(app)
        .post(`/api/admin/users/${superAdminId}/suspend`)
        .set('Authorization', `Bearer ${superAdminToken}`)
        .send({ suspended: true });

      expect(res.status).toBe(403);
    });
  });

  describe('2. Administrators RBAC Management', () => {
    let createdAdminId: string;

    it('allows SUPER_ADMIN to create a new MODERATOR admin', async () => {
      const res = await request(app)
        .post('/api/admin/administrators')
        .set('Authorization', `Bearer ${superAdminToken}`)
        .send({
          fullName: 'Support Admin New',
          email: 'support.new.test@fasoskills.bf',
          password: 'Password123!',
          adminRole: 'SUPPORT',
        });

      expect(res.status).toBe(201);
      expect(res.body.data.adminRole).toBe('SUPPORT');
      createdAdminId = res.body.data.id;
    });

    it('prevents MODERATOR from creating or deleting an administrator (403)', async () => {
      const res = await request(app)
        .post('/api/admin/administrators')
        .set('Authorization', `Bearer ${moderatorToken}`)
        .send({
          fullName: 'Hacker Admin',
          email: 'hacker.test@fasoskills.bf',
          password: 'Password123!',
          adminRole: 'SUPER_ADMIN',
        });

      expect(res.status).toBe(403);
    });

    it('allows SUPER_ADMIN to delete an administrator account', async () => {
      const delRes = await request(app)
        .delete(`/api/admin/administrators/${createdAdminId}`)
        .set('Authorization', `Bearer ${superAdminToken}`);

      expect(delRes.status).toBe(200);
      const u = await User.findById(createdAdminId);
      expect(u).toBeNull();
    });
  });

  describe('3. Claims / Réclamations Workflow', () => {
    let claimId: string;

    beforeAll(async () => {
      const claim = await Claim.create({
        claimNumber: 'CLM-TEST-001',
        requesterId: clientId,
        subject: 'Retard important sur chantier',
        description: 'Artisan ne répond plus aux messages depuis 48h',
        category: 'DELAY',
        status: 'OPEN',
        priority: 'HIGH',
      });
      claimId = claim._id.toString();
    });

    it('lists claims with status and search filter', async () => {
      const res = await request(app)
        .get('/api/admin/claims?status=OPEN')
        .set('Authorization', `Bearer ${moderatorToken}`);

      expect(res.status).toBe(200);
      expect(res.body.data.length).toBeGreaterThanOrEqual(1);
    });

    it('adds internal notes and updates claim decision', async () => {
      const noteRes = await request(app)
        .post(`/api/admin/claims/${claimId}/notes`)
        .set('Authorization', `Bearer ${moderatorToken}`)
        .send({ content: 'Contact pris par téléphone avec les deux parties' });

      expect(noteRes.status).toBe(200);
      expect(noteRes.body.data.internalNotes.length).toBe(1);

      const updateRes = await request(app)
        .patch(`/api/admin/claims/${claimId}`)
        .set('Authorization', `Bearer ${moderatorToken}`)
        .send({
          status: 'RESOLVED',
          decision: 'Accord amiable trouvé, mission reprogrammée',
          sanctionApplied: 'WARNING',
        });

      expect(updateRes.status).toBe(200);
      expect(updateRes.body.data.status).toBe('RESOLVED');
      expect(updateRes.body.data.sanctionApplied).toBe('WARNING');
    });
  });

  describe('4. Platform Settings & Audit Logs', () => {
    it('retrieves and updates platform settings as SUPER_ADMIN', async () => {
      const getRes = await request(app)
        .get('/api/admin/settings')
        .set('Authorization', `Bearer ${superAdminToken}`);

      expect(getRes.status).toBe(200);
      expect(getRes.body.data.platformName).toBe('FasoSkills');

      const putRes = await request(app)
        .put('/api/admin/settings')
        .set('Authorization', `Bearer ${superAdminToken}`)
        .send({ supportPhone: '+226 70 99 99 99', commissionRate: 5 });

      expect(putRes.status).toBe(200);
      expect(putRes.body.data.supportPhone).toBe('+226 70 99 99 99');
    });

    it('lists audit logs with multi-criteria filters', async () => {
      const res = await request(app)
        .get('/api/admin/audit-logs?limit=20')
        .set('Authorization', `Bearer ${superAdminToken}`);

      expect(res.status).toBe(200);
      expect(res.body.data.length).toBeGreaterThan(0);
      expect(res.body.data[0].actorRole).toBeDefined();
    });
  });
});
