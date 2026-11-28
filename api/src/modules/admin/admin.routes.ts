import { Router } from 'express';
import {
  authenticate,
  requireRole,
  requireAdminRole,
  requirePermission,
} from '../../core/middlewares/auth.js';
import { validate } from '../../core/middlewares/validate.js';
import { idParamSchema } from '../../core/utils/validation.js';
import { adminController } from './admin.controller.js';
import { artisanController } from '../artisans/artisan.controller.js';
import {
  adminArtisansQuerySchema,
  rejectArtisanSchema,
} from '../artisans/artisan.schema.js';
import { categoryController } from '../categories/category.controller.js';
import { reportController } from '../reports/report.controller.js';
import {
  adminReportsQuerySchema,
  deleteContentBodySchema,
  deleteContentParamsSchema,
  dismissReportSchema,
} from '../reports/report.schema.js';
import {
  adminUsersQuerySchema,
  suspendUserSchema,
  updateUserSchema,
  createAdminSchema,
  updateAdminSchema,
  adminRequestsQuerySchema,
  adminClaimsQuerySchema,
  updateClaimSchema,
  addClaimNoteSchema,
  auditLogsQuerySchema,
  updateSettingsSchema,
} from './admin.schema.js';

const router = Router();

// Toutes les routes /api/admin/* nécessitent d'être authentifié comme 'admin'
router.use(authenticate, requireRole(['admin']));

// A. Tableau de bord & Statistiques
router.get('/stats', adminController.getStats);

// B. Gestion des Utilisateurs
router.get(
  '/users',
  requirePermission('users:read'),
  validate({ query: adminUsersQuerySchema }),
  adminController.listUsers
);
router.get(
  '/users/:id',
  requirePermission('users:read'),
  validate({ params: idParamSchema }),
  adminController.getUserById
);
router.patch(
  '/users/:id',
  requirePermission('users:write'),
  validate({ params: idParamSchema, body: updateUserSchema }),
  adminController.updateUser
);
router.post(
  '/users/:id/suspend',
  requirePermission('users:write'),
  validate({ params: idParamSchema, body: suspendUserSchema }),
  adminController.suspendUser
);

// C. Gestion des Artisans (Workflow de vérification & gestion)
router.get(
  '/artisans',
  requirePermission('artisans:read'),
  validate({ query: adminArtisansQuerySchema }),
  artisanController.adminList
);
router.get(
  '/artisans/:id',
  requirePermission('artisans:read'),
  validate({ params: idParamSchema }),
  artisanController.adminGetById
);
router.post(
  '/artisans/:id/verify',
  requirePermission('artisans:write'),
  validate({ params: idParamSchema }),
  artisanController.verify
);
router.post(
  '/artisans/:id/reject',
  requirePermission('artisans:write'),
  validate({ params: idParamSchema, body: rejectArtisanSchema }),
  artisanController.reject
);

// D. Gestion des Catégories
router.get(
  '/categories',
  requirePermission('categories:read'),
  categoryController.adminList
);

// E. Gestion des Demandes de services
router.get(
  '/requests',
  requirePermission('requests:read'),
  validate({ query: adminRequestsQuerySchema }),
  adminController.listRequests
);
router.get(
  '/requests/:id',
  requirePermission('requests:read'),
  validate({ params: idParamSchema }),
  adminController.getRequestById
);
router.patch(
  '/requests/:id/status',
  requirePermission('requests:write'),
  validate({ params: idParamSchema }),
  adminController.updateRequestStatus
);

// F. Gestion des Réclamations (Claims)
router.get(
  '/claims',
  requirePermission('claims:read'),
  validate({ query: adminClaimsQuerySchema }),
  adminController.listClaims
);
router.get(
  '/claims/:id',
  requirePermission('claims:read'),
  validate({ params: idParamSchema }),
  adminController.getClaimById
);
router.patch(
  '/claims/:id',
  requirePermission('claims:write'),
  validate({ params: idParamSchema, body: updateClaimSchema }),
  adminController.updateClaim
);
router.post(
  '/claims/:id/notes',
  requirePermission('claims:write'),
  validate({ params: idParamSchema, body: addClaimNoteSchema }),
  adminController.addClaimNote
);

// Signalements existants & modération de contenu
router.get(
  '/reports',
  requirePermission('reports:read'),
  validate({ query: adminReportsQuerySchema }),
  reportController.adminList
);
router.patch(
  '/reports/:id',
  requirePermission('reports:write'),
  validate({ params: idParamSchema, body: dismissReportSchema }),
  reportController.dismiss
);
router.delete(
  '/content/:type/:id',
  requirePermission('reports:write'),
  validate({ params: deleteContentParamsSchema, body: deleteContentBodySchema }),
  reportController.deleteContent
);
router.get('/moderation-logs', reportController.listLogs);

// H. Gestion des Administrateurs (Réservé SUPER_ADMIN / ADMIN)
router.get(
  '/administrators',
  requireAdminRole(['SUPER_ADMIN', 'ADMIN']),
  adminController.listAdministrators
);
router.post(
  '/administrators',
  requireAdminRole(['SUPER_ADMIN']),
  validate({ body: createAdminSchema }),
  adminController.createAdministrator
);
router.patch(
  '/administrators/:id',
  requireAdminRole(['SUPER_ADMIN']),
  validate({ params: idParamSchema, body: updateAdminSchema }),
  adminController.updateAdministrator
);
router.delete(
  '/administrators/:id',
  requireAdminRole(['SUPER_ADMIN']),
  validate({ params: idParamSchema }),
  adminController.deleteAdministrator
);

// I. Journal d'Audit
router.get(
  '/audit-logs',
  requirePermission('logs:read'),
  validate({ query: auditLogsQuerySchema }),
  adminController.listAuditLogs
);

// J. Paramètres généraux
router.get('/settings', adminController.getSettings);
router.put(
  '/settings',
  requireAdminRole(['SUPER_ADMIN']),
  validate({ body: updateSettingsSchema }),
  adminController.updateSettings
);

export default router;
