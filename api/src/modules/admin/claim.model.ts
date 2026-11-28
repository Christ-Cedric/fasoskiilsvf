import mongoose, { Schema, type Document } from 'mongoose';

export type ClaimStatus = 'OPEN' | 'IN_PROGRESS' | 'RESOLVED' | 'REJECTED';
export type ClaimPriority = 'LOW' | 'MEDIUM' | 'HIGH' | 'URGENT';

export interface IInternalNote {
  authorId: mongoose.Types.ObjectId;
  authorName: string;
  content: string;
  createdAt: Date;
}

export interface IClaim extends Document {
  claimNumber: string;
  requesterId: mongoose.Types.ObjectId;
  targetUserId?: mongoose.Types.ObjectId;
  serviceRequestId?: mongoose.Types.ObjectId;
  subject: string;
  category: 'SERVICE_QUALITY' | 'PAYMENT' | 'BEHAVIOR' | 'DELAY' | 'OTHER';
  description: string;
  status: ClaimStatus;
  priority: ClaimPriority;
  assignedTo?: mongoose.Types.ObjectId;
  assignedAdminName?: string;
  internalNotes: IInternalNote[];
  decision?: string;
  sanctionApplied?: 'NONE' | 'WARNING' | 'SUSPENSION' | 'BAN';
  resolvedAt?: Date;
  resolvedBy?: mongoose.Types.ObjectId;
  createdAt: Date;
  updatedAt: Date;
}

const internalNoteSchema = new Schema<IInternalNote>(
  {
    authorId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    authorName: { type: String, required: true },
    content: { type: String, required: true, trim: true },
    createdAt: { type: Date, default: Date.now },
  },
  { _id: true }
);

const claimSchema = new Schema<IClaim>(
  {
    claimNumber: { type: String, required: true, unique: true, index: true },
    requesterId: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    targetUserId: { type: Schema.Types.ObjectId, ref: 'User', index: true },
    serviceRequestId: { type: Schema.Types.ObjectId, ref: 'ServiceRequest', index: true },
    subject: { type: String, required: true, trim: true },
    category: {
      type: String,
      enum: ['SERVICE_QUALITY', 'PAYMENT', 'BEHAVIOR', 'DELAY', 'OTHER'],
      default: 'SERVICE_QUALITY',
      index: true,
    },
    description: { type: String, required: true, trim: true },
    status: {
      type: String,
      enum: ['OPEN', 'IN_PROGRESS', 'RESOLVED', 'REJECTED'],
      default: 'OPEN',
      index: true,
    },
    priority: {
      type: String,
      enum: ['LOW', 'MEDIUM', 'HIGH', 'URGENT'],
      default: 'MEDIUM',
      index: true,
    },
    assignedTo: { type: Schema.Types.ObjectId, ref: 'User', index: true },
    assignedAdminName: { type: String },
    internalNotes: { type: [internalNoteSchema], default: [] },
    decision: { type: String, trim: true },
    sanctionApplied: {
      type: String,
      enum: ['NONE', 'WARNING', 'SUSPENSION', 'BAN'],
      default: 'NONE',
    },
    resolvedAt: { type: Date },
    resolvedBy: { type: Schema.Types.ObjectId, ref: 'User' },
  },
  { timestamps: true }
);

claimSchema.index({ status: 1, priority: 1, createdAt: -1 });

export const Claim = mongoose.model<IClaim>('Claim', claimSchema);
