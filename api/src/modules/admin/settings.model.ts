import mongoose, { Schema, type Document } from 'mongoose';

export interface IPlatformSettings extends Document {
  platformName: string;
  supportEmail: string;
  supportPhone: string;
  maintenanceMode: boolean;
  registrationOpen: boolean;
  commissionRate: number;
  serviceZones: string[];
  allowedCategories: string[];
  security: {
    minPasswordLength: number;
    requireOtpForReset: boolean;
    sessionTimeoutMinutes: number;
    maxLoginAttempts: number;
  };
  notifications: {
    emailNotificationsEnabled: boolean;
    smsNotificationsEnabled: boolean;
  };
  updatedBy?: mongoose.Types.ObjectId;
  updatedAt: Date;
}

const platformSettingsSchema = new Schema<IPlatformSettings>(
  {
    platformName: { type: String, default: 'FasoSkills', trim: true },
    supportEmail: { type: String, default: 'contact@fasoskills.bf', trim: true },
    supportPhone: { type: String, default: '+226 70 00 00 00', trim: true },
    maintenanceMode: { type: Boolean, default: false },
    registrationOpen: { type: Boolean, default: true },
    commissionRate: { type: Number, default: 0, min: 0, max: 100 },
    serviceZones: {
      type: [String],
      default: [
        'Ouagadougou',
        'Bobo-Dioulasso',
        'Koudougou',
        'Ouahigouya',
        'Banfora',
        'Dédougou',
        'Kaya',
        'Fada N’Gourma',
      ],
    },
    allowedCategories: { type: [String], default: [] },
    security: {
      minPasswordLength: { type: Number, default: 6 },
      requireOtpForReset: { type: Boolean, default: true },
      sessionTimeoutMinutes: { type: Number, default: 60 },
      maxLoginAttempts: { type: Number, default: 5 },
    },
    notifications: {
      emailNotificationsEnabled: { type: Boolean, default: true },
      smsNotificationsEnabled: { type: Boolean, default: false },
    },
    updatedBy: { type: Schema.Types.ObjectId, ref: 'User' },
  },
  { timestamps: true }
);

export const PlatformSettings = mongoose.model<IPlatformSettings>(
  'PlatformSettings',
  platformSettingsSchema
);
