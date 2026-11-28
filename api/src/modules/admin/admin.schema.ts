import { z } from 'zod';
import { paginationQuerySchema } from '../../core/utils/pagination.js';

export const adminUsersQuerySchema = paginationQuerySchema.extend({
  role: z.enum(['client', 'artisan', 'admin']).optional(),
  status: z.enum(['active', 'suspended']).optional(),
  search: z.string().optional(),
});
export type AdminUsersQuery = z.infer<typeof adminUsersQuerySchema>;

export const suspendUserSchema = z.object({
  suspended: z.boolean(),
  reason: z.string().optional(),
});

export const updateUserSchema = z.object({
  fullName: z.string().min(2).optional(),
  phone: z.string().optional(),
  isVerified: z.boolean().optional(),
});

export const createAdminSchema = z.object({
  fullName: z.string().min(2, 'Le nom doit comporter au moins 2 caractères'),
  email: z.string().email('Adresse email invalide'),
  password: z.string().min(6, 'Le mot de passe doit comporter au moins 6 caractères'),
  phone: z.string().optional(),
  adminRole: z.enum(['SUPER_ADMIN', 'ADMIN', 'MODERATOR', 'SUPPORT']),
  permissions: z.array(z.string()).optional(),
});

export const updateAdminSchema = z.object({
  fullName: z.string().min(2).optional(),
  phone: z.string().optional(),
  adminRole: z.enum(['SUPER_ADMIN', 'ADMIN', 'MODERATOR', 'SUPPORT']).optional(),
  permissions: z.array(z.string()).optional(),
  isSuspended: z.boolean().optional(),
});

export const adminRequestsQuerySchema = paginationQuerySchema.extend({
  status: z
    .enum(['pending', 'accepted', 'in_progress', 'completed', 'cancelled'])
    .optional(),
  city: z.string().optional(),
  search: z.string().optional(),
});
export type AdminRequestsQuery = z.infer<typeof adminRequestsQuerySchema>;

export const adminClaimsQuerySchema = paginationQuerySchema.extend({
  status: z.enum(['OPEN', 'IN_PROGRESS', 'RESOLVED', 'REJECTED']).optional(),
  priority: z.enum(['LOW', 'MEDIUM', 'HIGH', 'URGENT']).optional(),
  category: z.string().optional(),
  search: z.string().optional(),
});
export type AdminClaimsQuery = z.infer<typeof adminClaimsQuerySchema>;

export const updateClaimSchema = z.object({
  status: z.enum(['OPEN', 'IN_PROGRESS', 'RESOLVED', 'REJECTED']).optional(),
  priority: z.enum(['LOW', 'MEDIUM', 'HIGH', 'URGENT']).optional(),
  assignedTo: z.string().optional(),
  decision: z.string().optional(),
  sanctionApplied: z.enum(['NONE', 'WARNING', 'SUSPENSION', 'BAN']).optional(),
});

export const addClaimNoteSchema = z.object({
  content: z.string().min(1, 'La note ne peut pas être vide'),
});

export const auditLogsQuerySchema = paginationQuerySchema.extend({
  adminId: z.string().optional(),
  action: z.string().optional(),
  module: z.string().optional(),
  startDate: z.string().optional(),
  endDate: z.string().optional(),
  search: z.string().optional(),
});
export type AuditLogsQuery = z.infer<typeof auditLogsQuerySchema>;

export const updateSettingsSchema = z.object({
  platformName: z.string().optional(),
  supportEmail: z.string().email().optional(),
  supportPhone: z.string().optional(),
  maintenanceMode: z.boolean().optional(),
  registrationOpen: z.boolean().optional(),
  commissionRate: z.number().min(0).max(100).optional(),
  serviceZones: z.array(z.string()).optional(),
  security: z
    .object({
      minPasswordLength: z.number().optional(),
      requireOtpForReset: z.boolean().optional(),
      sessionTimeoutMinutes: z.number().optional(),
      maxLoginAttempts: z.number().optional(),
    })
    .optional(),
  notifications: z
    .object({
      emailNotificationsEnabled: z.boolean().optional(),
      smsNotificationsEnabled: z.boolean().optional(),
    })
    .optional(),
});
