import type { Request, Response, NextFunction } from 'express';
import { adminService } from './admin.service.js';

export class AdminController {
  // A. STATISTIQUES & TABLEAU DE BORD
  public async getStats(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const period = req.query.period as string | undefined;
      const stats = await adminService.getStats(period);
      res.status(200).json({ data: stats });
    } catch (err) {
      next(err);
    }
  }

  // B. GESTION DES UTILISATEURS
  public async listUsers(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const result = await adminService.listUsers(req.query as any);
      res.status(200).json(result);
    } catch (err) {
      next(err);
    }
  }

  public async getUserById(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const user = await adminService.getUserById(req.params.id as string);
      res.status(200).json({ data: user });
    } catch (err) {
      next(err);
    }
  }

  public async updateUser(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const user = await adminService.updateUser(
        req.params.id as string,
        req.body,
        req.user!.id,
        req.ip
      );
      res.status(200).json({ data: user });
    } catch (err) {
      next(err);
    }
  }

  public async suspendUser(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const user = await adminService.suspendUser(
        req.params.id as string,
        req.body.suspended,
        req.body.reason,
        req.user!.id,
        req.ip
      );
      res.status(200).json({ data: user });
    } catch (err) {
      next(err);
    }
  }

  // E. GESTION DES DEMANDES
  public async listRequests(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const result = await adminService.listRequests(req.query as any);
      res.status(200).json(result);
    } catch (err) {
      next(err);
    }
  }

  public async getRequestById(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const data = await adminService.getRequestById(req.params.id as string);
      res.status(200).json({ data });
    } catch (err) {
      next(err);
    }
  }

  public async updateRequestStatus(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const updated = await adminService.updateRequestStatus(
        req.params.id as string,
        req.body.status,
        req.user!.id,
        req.ip
      );
      res.status(200).json({ data: updated });
    } catch (err) {
      next(err);
    }
  }

  // F. GESTION DES RÉCLAMATIONS
  public async listClaims(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const result = await adminService.listClaims(req.query as any);
      res.status(200).json(result);
    } catch (err) {
      next(err);
    }
  }

  public async getClaimById(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const claim = await adminService.getClaimById(req.params.id as string);
      res.status(200).json({ data: claim });
    } catch (err) {
      next(err);
    }
  }

  public async updateClaim(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const updated = await adminService.updateClaim(
        req.params.id as string,
        req.body,
        req.user!.id,
        req.ip
      );
      res.status(200).json({ data: updated });
    } catch (err) {
      next(err);
    }
  }

  public async addClaimNote(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const claim = await adminService.addClaimNote(
        req.params.id as string,
        req.body.content,
        req.user!.id
      );
      res.status(200).json({ data: claim });
    } catch (err) {
      next(err);
    }
  }

  // H. GESTION DES ADMINISTRATEURS (RBAC)
  public async listAdministrators(_req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const admins = await adminService.listAdministrators();
      res.status(200).json({ data: admins });
    } catch (err) {
      next(err);
    }
  }

  public async createAdministrator(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const admin = await adminService.createAdministrator(req.body, req.user!.id, req.ip);
      res.status(201).json({ data: admin });
    } catch (err) {
      next(err);
    }
  }

  public async updateAdministrator(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const updated = await adminService.updateAdministrator(
        req.params.id as string,
        req.body,
        req.user!.id,
        req.ip
      );
      res.status(200).json({ data: updated });
    } catch (err) {
      next(err);
    }
  }

  public async deleteAdministrator(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const result = await adminService.deleteAdministrator(req.params.id as string, req.user!.id, req.ip);
      res.status(200).json(result);
    } catch (err) {
      next(err);
    }
  }

  // I. LOGS & JOURNAL D'AUDIT
  public async listAuditLogs(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const result = await adminService.listAuditLogs(req.query as any);
      res.status(200).json(result);
    } catch (err) {
      next(err);
    }
  }

  // J. PARAMÈTRES
  public async getSettings(_req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const settings = await adminService.getSettings();
      res.status(200).json({ data: settings });
    } catch (err) {
      next(err);
    }
  }

  public async updateSettings(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const updated = await adminService.updateSettings(req.body, req.user!.id, req.ip);
      res.status(200).json({ data: updated });
    } catch (err) {
      next(err);
    }
  }
}

export const adminController = new AdminController();
