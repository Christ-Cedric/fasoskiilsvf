import mongoose, { Schema, type Document } from 'mongoose';

export type AuditAction =
  | 'login'
  | 'logout'
  | 'create_admin'
  | 'update_admin'
  | 'update_permissions'
  | 'delete_admin'
  | 'verify_artisan'
  | 'reject_artisan'
  | 'suspend_user'
  | 'reactivate_user'
  | 'update_user'
  | 'delete_content'
  | 'dismiss_report'
  | 'resolve_claim'
  | 'update_claim'
  | 'update_request_status'
  | 'update_settings';

export type AuditModule =
  | 'auth'
  | 'administrators'
  | 'users'
  | 'artisans'
  | 'requests'
  | 'claims'
  | 'categories'
  | 'settings'
  | 'content';

export interface IAuditLog extends Document {
  adminId: mongoose.Types.ObjectId;
  actorName: string;
  actorRole: string;
  action: AuditAction;
  module: AuditModule;
  description: string;
  targetId?: mongoose.Types.ObjectId;
  targetType?: string;
  ip?: string;
  status: 'SUCCESS' | 'FAILURE';
  metadata?: Record<string, unknown>;
  createdAt: Date;
}

const auditLogSchema = new Schema<IAuditLog>(
  {
    adminId: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    actorName: { type: String, required: true, trim: true },
    actorRole: { type: String, required: true, trim: true, index: true },
    action: { type: String, required: true, index: true },
    module: { type: String, required: true, index: true },
    description: { type: String, required: true, trim: true },
    targetId: { type: Schema.Types.ObjectId, index: true },
    targetType: { type: String, trim: true },
    ip: { type: String, trim: true },
    status: { type: String, enum: ['SUCCESS', 'FAILURE'], default: 'SUCCESS', index: true },
    metadata: { type: Schema.Types.Mixed },
  },
  { timestamps: { createdAt: true, updatedAt: false } }
);

auditLogSchema.index({ createdAt: -1 });
auditLogSchema.index({ module: 1, action: 1, createdAt: -1 });

export const AuditLog = mongoose.model<IAuditLog>('AuditLog', auditLogSchema);
