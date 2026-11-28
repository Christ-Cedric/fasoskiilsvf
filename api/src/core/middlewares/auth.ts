import type { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import { env } from '../../config/env.js';
import { UnauthorizedError, ForbiddenError } from '../errors/app-error.js';
import { User, type AdminRole } from '../../modules/auth/auth.model.js';

export interface AuthUser {
  id: string;
  email: string;
  role: 'client' | 'artisan' | 'admin';
  adminRole?: AdminRole;
  permissions?: string[];
  artisanProfileId?: string;
}

declare global {
  namespace Express {
    interface Request {
      user?: AuthUser;
    }
  }
}

export function authenticate(req: Request, _res: Response, next: NextFunction): void {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    next(new UnauthorizedError('Missing or malformed Authorization header'));
    return;
  }

  const token = authHeader.split(' ')[1];
  try {
    const payload = jwt.verify(token, env.JWT_ACCESS_SECRET) as AuthUser;
    req.user = {
      id: payload.id,
      email: payload.email,
      role: payload.role,
      adminRole: payload.adminRole,
      permissions: payload.permissions || [],
      artisanProfileId: payload.artisanProfileId,
    };
    next();
  } catch {
    next(new UnauthorizedError('Invalid or expired token'));
  }
}

export function optionalAuthenticate(req: Request, _res: Response, next: NextFunction): void {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    next();
    return;
  }

  const token = authHeader.split(' ')[1];
  try {
    const payload = jwt.verify(token, env.JWT_ACCESS_SECRET) as AuthUser;
    req.user = {
      id: payload.id,
      email: payload.email,
      role: payload.role,
      adminRole: payload.adminRole,
      permissions: payload.permissions || [],
      artisanProfileId: payload.artisanProfileId,
    };
  } catch {
    // Ignore invalid optional token on public routes
  }
  next();
}

export function requireRole(allowedRoles: Array<'client' | 'artisan' | 'admin'>) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    if (!req.user) {
      next(new UnauthorizedError());
      return;
    }
    if (!allowedRoles.includes(req.user.role)) {
      next(new ForbiddenError(`Requires one of roles: ${allowedRoles.join(', ')}`));
      return;
    }
    next();
  };
}

/**
 * Middleware RBAC granulaire pour l'administration.
 * SUPER_ADMIN dispose de tous les accès par défaut.
 */
export function requireAdminRole(allowedAdminRoles: AdminRole[]) {
  return async (req: Request, _res: Response, next: NextFunction): Promise<void> => {
    if (!req.user || req.user.role !== 'admin') {
      next(new ForbiddenError('Accès réservé aux administrateurs'));
      return;
    }

    // Récupérer le rôle d'administration en base si nécessaire
    let adminRole = req.user.adminRole;
    if (!adminRole) {
      const u = await User.findById(req.user.id).select('adminRole permissions isSuspended');
      if (u) {
        if (u.isSuspended) {
          next(new ForbiddenError('Votre compte administrateur est suspendu'));
          return;
        }
        adminRole = u.adminRole || 'ADMIN';
        req.user.adminRole = adminRole;
        req.user.permissions = u.permissions || [];
      }
    }

    if (adminRole === 'SUPER_ADMIN') {
      return next();
    }

    if (!adminRole || !allowedAdminRoles.includes(adminRole)) {
      next(
        new ForbiddenError(
          `Action requérant l'un des rôles : ${allowedAdminRoles.join(', ')} (votre rôle : ${adminRole})`
        )
      );
      return;
    }
    next();
  };
}

/**
 * Vérification des permissions fines de l'administrateur
 */
export function requirePermission(permission: string) {
  return async (req: Request, _res: Response, next: NextFunction): Promise<void> => {
    if (!req.user || req.user.role !== 'admin') {
      next(new ForbiddenError('Accès réservé aux administrateurs'));
      return;
    }

    const u = await User.findById(req.user.id).select('adminRole permissions isSuspended');
    if (!u) {
      next(new UnauthorizedError('Utilisateur non trouvé'));
      return;
    }

    if (u.isSuspended) {
      next(new ForbiddenError('Votre compte administrateur est suspendu'));
      return;
    }

    if (u.adminRole === 'SUPER_ADMIN' || !u.adminRole || u.adminRole === 'ADMIN') {
      return next();
    }

    const perms = u.permissions || [];
    if (!perms.includes(permission)) {
      next(
        new ForbiddenError(
          `Permission requise manquante : ${permission}`
        )
      );
      return;
    }
    next();
  };
}
