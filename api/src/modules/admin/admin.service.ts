import mongoose from 'mongoose';
import bcrypt from 'bcryptjs';
import { User, RefreshToken, type AdminRole } from '../auth/auth.model.js';
import { ArtisanProfile } from '../artisans/artisan.model.js';
import { ServiceRequest } from '../requests/request.model.js';
import { Quote } from '../quotes/quote.model.js';
import { Category } from '../categories/category.model.js';
import { Report } from '../reports/report.model.js';
import { AuditLog, type AuditAction, type AuditModule } from './audit-log.model.js';
import { Claim } from './claim.model.js';
import { PlatformSettings } from './settings.model.js';
import {
  BadRequestError,
  NotFoundError,
  ForbiddenError,
  ConflictError,
} from '../../core/errors/app-error.js';
import {
  formatPaginatedResult,
  type PaginatedResult,
} from '../../core/utils/pagination.js';
import type {
  AdminUsersQuery,
  AdminRequestsQuery,
  AdminClaimsQuery,
  AuditLogsQuery,
} from './admin.schema.js';

export class AdminService {
  /**
   * Enregistrer un événement dans le journal d'audit
   */
  public async logAction(params: {
    adminId: string;
    action: AuditAction;
    module: AuditModule;
    description: string;
    targetId?: string;
    targetType?: string;
    ip?: string;
    status?: 'SUCCESS' | 'FAILURE';
    metadata?: Record<string, unknown>;
  }) {
    try {
      const admin = await User.findById(params.adminId).select('fullName adminRole role');
      const actorName = admin?.fullName || 'Administrateur';
      const actorRole = admin?.adminRole || admin?.role || 'admin';

      await AuditLog.create({
        adminId: new mongoose.Types.ObjectId(params.adminId),
        actorName,
        actorRole,
        action: params.action,
        module: params.module,
        description: params.description,
        targetId: params.targetId ? new mongoose.Types.ObjectId(params.targetId) : undefined,
        targetType: params.targetType,
        ip: params.ip,
        status: params.status || 'SUCCESS',
        metadata: params.metadata,
      });
    } catch (e) {
      console.error('Erreur enregistrement log audit:', e);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // A. TABLEAU DE BORD & STATISTIQUES AVANCÉES
  // ─────────────────────────────────────────────────────────────────────────────
  public async getStats(period?: string) {
    const now = new Date();
    let startDate: Date | undefined;

    if (period === 'month') {
      startDate = new Date(now.getFullYear(), now.getMonth(), 1);
    } else if (period === 'year') {
      startDate = new Date(now.getFullYear(), 0, 1);
    } else if (period === 'week') {
      startDate = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000);
    }

    const dateFilter = startDate ? { createdAt: { $gte: startDate } } : {};

    const [
      userCounts,
      artisanCounts,
      requestCounts,
      quoteStats,
      categoryCounts,
      reportCounts,
      claimCounts,
      suspendedUsersCount,
      requestsByCategory,
      artisansByCity,
      recentAuditLogs,
      monthlyRegistrations,
    ] = await Promise.all([
      User.aggregate([{ $match: dateFilter }, { $group: { _id: '$role', count: { $sum: 1 } } }]),
      ArtisanProfile.aggregate([
        {
          $group: {
            _id: {
              $cond: [
                { $eq: ['$isVerified', true] },
                'verified',
                {
                  $cond: [
                    { $eq: ['$verificationStatus', 'rejected'] },
                    'rejected',
                    'pending',
                  ],
                },
              ],
            },
            count: { $sum: 1 },
          },
        },
      ]),
      ServiceRequest.aggregate([
        { $match: dateFilter },
        { $group: { _id: '$status', count: { $sum: 1 } } },
      ]),
      Quote.aggregate([
        {
          $group: {
            _id: '$status',
            count: { $sum: 1 },
            totalAmount: { $sum: '$amount' },
          },
        },
      ]),
      Category.aggregate([{ $group: { _id: '$isActive', count: { $sum: 1 } } }]),
      Report.aggregate([{ $group: { _id: '$status', count: { $sum: 1 } } }]),
      Claim.aggregate([{ $group: { _id: '$status', count: { $sum: 1 } } }]),
      User.countDocuments({ isSuspended: true }),
      ServiceRequest.aggregate([
        { $group: { _id: '$categoryId', count: { $sum: 1 } } },
        {
          $lookup: {
            from: 'categories',
            localField: '_id',
            foreignField: '_id',
            as: 'category',
          },
        },
        { $unwind: { path: '$category', preserveNullAndEmptyArrays: true } },
        {
          $project: {
            _id: 0,
            categoryId: '$_id',
            name: { $ifNull: ['$category.name', 'Autre'] },
            slug: { $ifNull: ['$category.slug', 'autre'] },
            count: 1,
          },
        },
        { $sort: { count: -1 } },
        { $limit: 10 },
      ]),
      ArtisanProfile.aggregate([
        {
          $group: {
            _id: '$city',
            count: { $sum: 1 },
            verifiedCount: { $sum: { $cond: ['$isVerified', 1, 0] } },
          },
        },
        {
          $project: {
            _id: 0,
            city: '$_id',
            count: 1,
            verifiedCount: 1,
          },
        },
        { $sort: { count: -1 } },
        { $limit: 10 },
      ]),
      AuditLog.find().sort({ createdAt: -1 }).limit(10).lean(),
      User.aggregate([
        {
          $group: {
            _id: {
              year: { $year: '$createdAt' },
              month: { $month: '$createdAt' },
              role: '$role',
            },
            count: { $sum: 1 },
          },
        },
        { $sort: { '_id.year': 1, '_id.month': 1 } },
      ]),
    ]);

    const toCountMap = (rows: Array<{ _id: any; count: number }>) => {
      const map: Record<string, number> = {};
      for (const row of rows) {
        map[String(row._id)] = row.count;
      }
      return map;
    };

    const usersMap = toCountMap(userCounts);
    const artisansMap = toCountMap(artisanCounts);
    const requestsMap = toCountMap(requestCounts);
    const categoriesMap = toCountMap(categoryCounts);
    const reportsMap = toCountMap(reportCounts);
    const claimsMap = toCountMap(claimCounts);

    let quotesTotal = 0;
    let quotesPending = 0;
    let quotesAccepted = 0;
    let quotesRejected = 0;
    let totalAcceptedAmount = 0;
    let totalAllQuoteAmount = 0;

    for (const row of quoteStats) {
      quotesTotal += row.count;
      totalAllQuoteAmount += row.totalAmount;
      if (row._id === 'pending') quotesPending = row.count;
      if (row._id === 'accepted') {
        quotesAccepted = row.count;
        totalAcceptedAmount = row.totalAmount;
      }
      if (row._id === 'rejected') quotesRejected = row.count;
    }

    const usersTotal =
      (usersMap.client ?? 0) + (usersMap.artisan ?? 0) + (usersMap.admin ?? 0);
    const artisansTotal =
      (artisansMap.verified ?? 0) +
      (artisansMap.pending ?? 0) +
      (artisansMap.rejected ?? 0);
    const requestsTotal =
      (requestsMap.pending ?? 0) +
      (requestsMap.accepted ?? 0) +
      (requestsMap.in_progress ?? 0) +
      (requestsMap.completed ?? 0) +
      (requestsMap.cancelled ?? 0);

    const completionRate =
      requestsTotal > 0
        ? Math.round(((requestsMap.completed ?? 0) / requestsTotal) * 100)
        : 0;
    const cancellationRate =
      requestsTotal > 0
        ? Math.round(((requestsMap.cancelled ?? 0) / requestsTotal) * 100)
        : 0;

    return {
      users: {
        total: usersTotal,
        clients: usersMap.client ?? 0,
        artisans: usersMap.artisan ?? 0,
        admins: usersMap.admin ?? 0,
        suspended: suspendedUsersCount,
      },
      artisans: {
        total: artisansTotal,
        verified: artisansMap.verified ?? 0,
        pending: artisansMap.pending ?? 0,
        rejected: artisansMap.rejected ?? 0,
      },
      requests: {
        total: requestsTotal,
        pending: requestsMap.pending ?? 0,
        inProgress: (requestsMap.in_progress ?? 0) + (requestsMap.accepted ?? 0),
        completed: requestsMap.completed ?? 0,
        cancelled: requestsMap.cancelled ?? 0,
        completionRate,
        cancellationRate,
      },
      quotes: {
        total: quotesTotal,
        pending: quotesPending,
        accepted: quotesAccepted,
        rejected: quotesRejected,
        totalAcceptedAmount,
        averageAmount: quotesTotal > 0 ? Math.round(totalAllQuoteAmount / quotesTotal) : 0,
      },
      categories: {
        total: (categoriesMap.true ?? 0) + (categoriesMap.false ?? 0),
        active: categoriesMap.true ?? 0,
      },
      reports: {
        total:
          (reportsMap.pending ?? 0) +
          (reportsMap.dismissed ?? 0) +
          (reportsMap.action_taken ?? 0),
        pending: reportsMap.pending ?? 0,
      },
      claims: {
        total:
          (claimsMap.OPEN ?? 0) +
          (claimsMap.IN_PROGRESS ?? 0) +
          (claimsMap.RESOLVED ?? 0) +
          (claimsMap.REJECTED ?? 0),
        open: claimsMap.OPEN ?? 0,
        inProgress: claimsMap.IN_PROGRESS ?? 0,
        resolved: claimsMap.RESOLVED ?? 0,
      },
      charts: {
        requestsByCategory,
        artisansByCity,
        requestsByStatus: [
          { status: 'pending', count: requestsMap.pending ?? 0 },
          {
            status: 'in_progress',
            count: (requestsMap.in_progress ?? 0) + (requestsMap.accepted ?? 0),
          },
          { status: 'completed', count: requestsMap.completed ?? 0 },
          { status: 'cancelled', count: requestsMap.cancelled ?? 0 },
        ],
        monthlyRegistrations,
      },
      recentActivities: recentAuditLogs,
    };
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // B. GESTION DES UTILISATEURS
  // ─────────────────────────────────────────────────────────────────────────────
  public async listUsers(query: AdminUsersQuery): Promise<PaginatedResult<any>> {
    const { page = 1, limit = 20, role, status, search } = query;
    const filter: Record<string, unknown> = {};

    if (role) filter.role = role;
    if (status === 'suspended') filter.isSuspended = true;
    if (status === 'active') filter.isSuspended = { $ne: true };

    if (search && search.trim().length > 0) {
      const q = search.trim();
      filter.$or = [
        { fullName: { $regex: q, $options: 'i' } },
        { email: { $regex: q, $options: 'i' } },
        { phone: { $regex: q, $options: 'i' } },
      ];
    }

    const total = await User.countDocuments(filter);
    const skip = (page - 1) * limit;

    const users = await User.find(filter)
      .select('-passwordHash')
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit)
      .lean();

    return formatPaginatedResult(users, total, page, limit);
  }

  public async getUserById(userId: string) {
    const user = await User.findById(userId).select('-passwordHash').lean();
    if (!user) throw new NotFoundError('Utilisateur introuvable');

    let artisanProfile = null;
    if (user.role === 'artisan') {
      artisanProfile = await ArtisanProfile.findOne({ userId: user._id })
        .populate('category', 'name icon')
        .lean();
    }

    const requestsCount = await ServiceRequest.countDocuments({
      clientId: user._id,
    });
    const recentRequests = await ServiceRequest.find({ clientId: user._id })
      .sort({ createdAt: -1 })
      .limit(5)
      .lean();

    const auditHistory = await AuditLog.find({ targetId: user._id })
      .sort({ createdAt: -1 })
      .limit(10)
      .lean();

    return {
      user,
      artisanProfile,
      stats: { requestsCount },
      recentRequests,
      auditHistory,
    };
  }

  public async updateUser(
    userId: string,
    data: { fullName?: string; phone?: string; isVerified?: boolean },
    adminId: string,
    ip?: string
  ) {
    const user = await User.findById(userId);
    if (!user) throw new NotFoundError('Utilisateur introuvable');

    if (data.fullName !== undefined) user.fullName = data.fullName;
    if (data.phone !== undefined) user.phone = data.phone;
    if (data.isVerified !== undefined) user.isVerified = data.isVerified;

    await user.save();

    await this.logAction({
      adminId,
      action: 'update_user',
      module: 'users',
      description: `Mise à jour des informations de ${user.fullName} (${user.email})`,
      targetId: userId,
      targetType: 'User',
      ip,
      metadata: data,
    });

    return user;
  }

  public async suspendUser(
    userId: string,
    suspended: boolean,
    reason: string | undefined,
    adminId: string,
    ip?: string
  ) {
    const user = await User.findById(userId);
    if (!user) throw new NotFoundError('Utilisateur introuvable');

    if (user.role === 'admin' && user.adminRole === 'SUPER_ADMIN') {
      throw new ForbiddenError('Impossible de suspendre le compte SUPER_ADMIN principal');
    }

    user.isSuspended = suspended;
    user.suspendedReason = suspended ? reason || 'Suspendu par un administrateur' : undefined;
    user.suspendedAt = suspended ? new Date() : undefined;
    user.suspendedBy = suspended ? new mongoose.Types.ObjectId(adminId) : undefined;

    await user.save();

    if (suspended) {
      // Close every open session: the account can no longer refresh its tokens.
      await RefreshToken.updateMany({ userId: user._id, isRevoked: false }, { isRevoked: true });
    }

    await this.logAction({
      adminId,
      action: suspended ? 'suspend_user' : 'reactivate_user',
      module: 'users',
      description: `${suspended ? 'Suspension' : 'Réactivation'} de l'utilisateur ${user.fullName} (${user.email}). Motif : ${reason || 'N/A'}`,
      targetId: userId,
      targetType: 'User',
      ip,
      metadata: { reason },
    });

    return user;
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // H. GESTION DES ADMINISTRATEURS (RBAC)
  // ─────────────────────────────────────────────────────────────────────────────
  public async listAdministrators(): Promise<any[]> {
    return User.find({ role: 'admin' })
      .select('-passwordHash')
      .sort({ createdAt: -1 })
      .lean();
  }

  public async createAdministrator(
    data: {
      fullName: string;
      email: string;
      password: string;
      phone?: string;
      adminRole: AdminRole;
      permissions?: string[];
    },
    adminId: string,
    ip?: string
  ) {
    const creator = await User.findById(adminId);
    if (!creator || creator.role !== 'admin') {
      throw new ForbiddenError('Seuls les administrateurs peuvent inviter des admins');
    }

    // Protection hiérarchique : seul un SUPER_ADMIN peut créer un SUPER_ADMIN
    if (data.adminRole === 'SUPER_ADMIN' && creator.adminRole !== 'SUPER_ADMIN') {
      throw new ForbiddenError('Seul un SUPER_ADMIN peut nommer un autre SUPER_ADMIN');
    }

    const existing = await User.findOne({ email: data.email.toLowerCase().trim() });
    if (existing) {
      throw new ConflictError('Un compte avec cette adresse email existe déjà');
    }

    const passwordHash = await bcrypt.hash(data.password, 10);
    const defaultPermissions = data.permissions && data.permissions.length > 0
      ? data.permissions
      : this.getDefaultPermissionsForRole(data.adminRole);

    const admin = await User.create({
      fullName: data.fullName.trim(),
      email: data.email.toLowerCase().trim(),
      phone: data.phone?.trim(),
      passwordHash,
      role: 'admin',
      adminRole: data.adminRole,
      permissions: defaultPermissions,
      isVerified: true,
      isSuspended: false,
    });

    await this.logAction({
      adminId,
      action: 'create_admin',
      module: 'administrators',
      description: `Création du compte administrateur ${admin.fullName} (${admin.email}) avec le rôle ${admin.adminRole}`,
      targetId: admin._id.toString(),
      targetType: 'User',
      ip,
      metadata: { role: admin.adminRole, permissions: defaultPermissions },
    });

    return {
      id: admin._id,
      fullName: admin.fullName,
      email: admin.email,
      adminRole: admin.adminRole,
      permissions: admin.permissions,
      createdAt: admin.createdAt,
    };
  }

  public async updateAdministrator(
    adminTargetId: string,
    data: {
      fullName?: string;
      phone?: string;
      adminRole?: AdminRole;
      permissions?: string[];
      isSuspended?: boolean;
    },
    adminId: string,
    ip?: string
  ) {
    const creator = await User.findById(adminId);
    if (!creator) throw new ForbiddenError('Administrateur non authentifié');

    const target = await User.findById(adminTargetId);
    if (!target || target.role !== 'admin') {
      throw new NotFoundError('Administrateur introuvable');
    }

    // Protection absolue du SUPER_ADMIN
    if (target.adminRole === 'SUPER_ADMIN') {
      if (creator.adminRole !== 'SUPER_ADMIN') {
        throw new ForbiddenError('Seul un SUPER_ADMIN peut modifier un SUPER_ADMIN');
      }
      if (data.isSuspended === true && target._id.toString() === adminId) {
        throw new ForbiddenError('Vous ne pouvez pas suspendre votre propre compte SUPER_ADMIN');
      }
    }

    if (data.fullName !== undefined) target.fullName = data.fullName;
    if (data.phone !== undefined) target.phone = data.phone;
    if (data.adminRole !== undefined) {
      if (data.adminRole === 'SUPER_ADMIN' && creator.adminRole !== 'SUPER_ADMIN') {
        throw new ForbiddenError('Seul un SUPER_ADMIN peut promouvoir au rang SUPER_ADMIN');
      }
      target.adminRole = data.adminRole;
    }
    if (data.permissions !== undefined) target.permissions = data.permissions;
    if (data.isSuspended !== undefined) target.isSuspended = data.isSuspended;

    await target.save();

    await this.logAction({
      adminId,
      action: 'update_admin',
      module: 'administrators',
      description: `Modification des accès de l'administrateur ${target.fullName} (${target.email})`,
      targetId: adminTargetId,
      targetType: 'User',
      ip,
      metadata: data,
    });

    return target;
  }

  public async deleteAdministrator(adminTargetId: string, adminId: string, ip?: string) {
    const creator = await User.findById(adminId);
    if (!creator || creator.adminRole !== 'SUPER_ADMIN') {
      throw new ForbiddenError('Seul un SUPER_ADMIN peut supprimer un compte administrateur');
    }

    const target = await User.findById(adminTargetId);
    if (!target || target.role !== 'admin') {
      throw new NotFoundError('Administrateur introuvable');
    }

    if (target._id.toString() === adminId) {
      throw new ForbiddenError('Impossible de supprimer votre propre compte SUPER_ADMIN');
    }

    await User.findByIdAndDelete(adminTargetId);

    await this.logAction({
      adminId,
      action: 'delete_admin',
      module: 'administrators',
      description: `Suppression du compte administrateur ${target.fullName} (${target.email})`,
      targetId: adminTargetId,
      targetType: 'User',
      ip,
    });

    return { success: true };
  }

  private getDefaultPermissionsForRole(role: AdminRole): string[] {
    switch (role) {
      case 'SUPER_ADMIN':
        return ['*'];
      case 'ADMIN':
        return [
          'users:read',
          'users:write',
          'artisans:read',
          'artisans:write',
          'requests:read',
          'requests:write',
          'claims:read',
          'claims:write',
          'categories:read',
          'categories:write',
          'stats:read',
          'logs:read',
        ];
      case 'MODERATOR':
        return [
          'artisans:read',
          'artisans:write',
          'claims:read',
          'claims:write',
          'reports:read',
          'reports:write',
          'users:read',
        ];
      case 'SUPPORT':
        return ['requests:read', 'claims:read', 'claims:write', 'users:read'];
      default:
        return [];
    }
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // E. GESTION DES DEMANDES DE PRESTATIONS (ServiceRequests)
  // ─────────────────────────────────────────────────────────────────────────────
  public async listRequests(query: AdminRequestsQuery): Promise<PaginatedResult<any>> {
    const { page = 1, limit = 20, status, city, search } = query;
    const filter: Record<string, unknown> = {};

    if (status) filter.status = status;
    if (city) filter.city = city;
    if (search && search.trim().length > 0) {
      filter.title = { $regex: search.trim(), $options: 'i' };
    }

    const total = await ServiceRequest.countDocuments(filter);
    const skip = (page - 1) * limit;

    const requests = await ServiceRequest.find(filter)
      .populate('clientId', 'fullName email phone')
      .populate('categoryId', 'name icon slug')
      .populate('acceptedQuoteId')
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit)
      .lean();

    return formatPaginatedResult(requests, total, page, limit);
  }

  public async getRequestById(requestId: string) {
    const req = await ServiceRequest.findById(requestId)
      .populate('clientId', 'fullName email phone profilePicture isVerified')
      .populate('categoryId', 'name icon slug')
      .populate('acceptedQuoteId')
      .lean();
    if (!req) throw new NotFoundError('Demande de service introuvable');

    const quotes = await Quote.find({ requestId })
      .populate({
        path: 'artisanId',
        populate: { path: 'userId', select: 'fullName email phone profilePicture' },
      })
      .sort({ createdAt: -1 })
      .lean();

    return { request: req, quotes };
  }

  public async updateRequestStatus(
    requestId: string,
    status: 'pending' | 'accepted' | 'in_progress' | 'completed' | 'cancelled',
    adminId: string,
    ip?: string
  ) {
    const req = await ServiceRequest.findById(requestId);
    if (!req) throw new NotFoundError('Demande de service introuvable');

    const oldStatus = req.status;
    req.status = status;
    await req.save();

    await this.logAction({
      adminId,
      action: 'update_request_status',
      module: 'requests',
      description: `Statut de la demande "${req.title}" modifié de ${oldStatus} à ${status}`,
      targetId: requestId,
      targetType: 'ServiceRequest',
      ip,
      metadata: { oldStatus, newStatus: status },
    });

    return req;
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // F. GESTION DES RÉCLAMATIONS (Claims)
  // ─────────────────────────────────────────────────────────────────────────────
  public async listClaims(query: AdminClaimsQuery): Promise<PaginatedResult<any>> {
    const { page = 1, limit = 20, status, priority, category, search } = query;
    const filter: Record<string, unknown> = {};

    if (status) filter.status = status;
    if (priority) filter.priority = priority;
    if (category) filter.category = category;
    if (search && search.trim().length > 0) {
      const q = search.trim();
      filter.$or = [
        { claimNumber: { $regex: q, $options: 'i' } },
        { subject: { $regex: q, $options: 'i' } },
        { description: { $regex: q, $options: 'i' } },
      ];
    }

    const total = await Claim.countDocuments(filter);
    const skip = (page - 1) * limit;

    const claims = await Claim.find(filter)
      .populate('requesterId', 'fullName email phone')
      .populate('targetUserId', 'fullName email phone role')
      .populate('serviceRequestId', 'title status')
      .populate('assignedTo', 'fullName email')
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit)
      .lean();

    return formatPaginatedResult(claims, total, page, limit);
  }

  public async getClaimById(claimId: string) {
    const claim = await Claim.findById(claimId)
      .populate('requesterId', 'fullName email phone profilePicture')
      .populate('targetUserId', 'fullName email phone role profilePicture')
      .populate('serviceRequestId')
      .populate('assignedTo', 'fullName email')
      .lean();

    if (!claim) throw new NotFoundError('Réclamation introuvable');
    return claim;
  }

  public async updateClaim(
    claimId: string,
    data: {
      status?: 'OPEN' | 'IN_PROGRESS' | 'RESOLVED' | 'REJECTED';
      priority?: 'LOW' | 'MEDIUM' | 'HIGH' | 'URGENT';
      assignedTo?: string;
      decision?: string;
      sanctionApplied?: 'NONE' | 'WARNING' | 'SUSPENSION' | 'BAN';
    },
    adminId: string,
    ip?: string
  ) {
    const claim = await Claim.findById(claimId);
    if (!claim) throw new NotFoundError('Réclamation introuvable');

    if (data.status) {
      claim.status = data.status;
      if (data.status === 'RESOLVED' || data.status === 'REJECTED') {
        claim.resolvedAt = new Date();
        claim.resolvedBy = new mongoose.Types.ObjectId(adminId);
      }
    }
    if (data.priority) claim.priority = data.priority;
    if (data.decision !== undefined) claim.decision = data.decision;
    if (data.sanctionApplied) claim.sanctionApplied = data.sanctionApplied;

    if (data.assignedTo) {
      const assignee = await User.findById(data.assignedTo);
      if (assignee) {
        claim.assignedTo = assignee._id;
        claim.assignedAdminName = assignee.fullName;
      }
    }

    await claim.save();

    await this.logAction({
      adminId,
      action: 'update_claim',
      module: 'claims',
      description: `Mise à jour du dossier réclamation ${claim.claimNumber}`,
      targetId: claimId,
      targetType: 'Claim',
      ip,
      metadata: data,
    });

    return claim;
  }

  public async addClaimNote(claimId: string, content: string, adminId: string) {
    const claim = await Claim.findById(claimId);
    if (!claim) throw new NotFoundError('Réclamation introuvable');

    const admin = await User.findById(adminId);
    const authorName = admin?.fullName || 'Administrateur';

    claim.internalNotes.push({
      authorId: new mongoose.Types.ObjectId(adminId),
      authorName,
      content,
      createdAt: new Date(),
    });

    await claim.save();
    return claim;
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // I. LOGS & JOURNAL D'AUDIT
  // ─────────────────────────────────────────────────────────────────────────────
  public async listAuditLogs(query: AuditLogsQuery): Promise<PaginatedResult<any>> {
    const { page = 1, limit = 25, adminId, action, module, startDate, endDate, search } = query;
    const filter: Record<string, unknown> = {};

    if (adminId) filter.adminId = adminId;
    if (action) filter.action = action;
    if (module) filter.module = module;

    if (startDate || endDate) {
      filter.createdAt = {};
      if (startDate) (filter.createdAt as any).$gte = new Date(startDate);
      if (endDate) (filter.createdAt as any).$lte = new Date(endDate);
    }

    if (search && search.trim().length > 0) {
      const q = search.trim();
      filter.$or = [
        { actorName: { $regex: q, $options: 'i' } },
        { description: { $regex: q, $options: 'i' } },
        { ip: { $regex: q, $options: 'i' } },
      ];
    }

    const total = await AuditLog.countDocuments(filter);
    const skip = (page - 1) * limit;

    const logs = await AuditLog.find(filter)
      .populate('adminId', 'fullName email role adminRole')
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit)
      .lean();

    return formatPaginatedResult(logs, total, page, limit);
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // J. PARAMÈTRES DE LA PLATEFORME
  // ─────────────────────────────────────────────────────────────────────────────
  public async getSettings() {
    let settings = await PlatformSettings.findOne();
    if (!settings) {
      settings = await PlatformSettings.create({});
    }
    return settings.toObject();
  }

  public async updateSettings(data: any, adminId: string, ip?: string) {
    let settings = await PlatformSettings.findOne();
    if (!settings) {
      settings = new PlatformSettings();
    }

    Object.assign(settings, data);
    settings.updatedBy = new mongoose.Types.ObjectId(adminId);
    await settings.save();

    await this.logAction({
      adminId,
      action: 'update_settings',
      module: 'settings',
      description: 'Mise à jour de la configuration générale de FasoSkills',
      ip,
      metadata: data,
    });

    return settings;
  }
}

export const adminService = new AdminService();
