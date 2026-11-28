import '../../../../../core/errors/result.dart';
import '../models/admin_extended_models.dart';

abstract class AdminExtendedRepository {
  // B. Utilisateurs
  Future<Result<List<AdminUser>>> getUsers(
      {String? role, String? status, String? search});
  Future<Result<void>> suspendUser(String userId,
      {required bool suspended, String? reason});

  // E. Demandes
  Future<Result<List<AdminRequestItem>>> getRequests(
      {String? status, String? search});
  Future<Result<void>> updateRequestStatus(String requestId, String status);

  // F. Réclamations
  Future<Result<List<AdminClaim>>> getClaims(
      {String? status, String? priority, String? search});
  Future<Result<void>> updateClaim(String claimId,
      {String? status, String? decision, String? sanctionApplied});
  Future<Result<void>> addClaimNote(String claimId, String content);

  // H. Administrateurs
  Future<Result<List<AdminUser>>> getAdministrators();
  Future<Result<void>> createAdministrator({
    required String fullName,
    required String email,
    required String password,
    required String adminRole,
    List<String>? permissions,
  });
  Future<Result<void>> updateAdministrator(String id,
      {String? adminRole, List<String>? permissions, bool? isSuspended});
  Future<Result<void>> deleteAdministrator(String id);

  // I. Logs d'audit
  Future<Result<List<AdminAuditLogItem>>> getAuditLogs(
      {String? module, String? search});

  // J. Paramètres
  Future<Result<Map<String, dynamic>>> getSettings();
  Future<Result<void>> updateSettings(Map<String, dynamic> settings);
}
