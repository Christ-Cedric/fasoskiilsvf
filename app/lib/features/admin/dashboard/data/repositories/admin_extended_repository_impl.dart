import '../../../../../core/errors/failure.dart';
import '../../../../../core/errors/result.dart';
import '../../../../../core/network/api_client.dart';
import '../../domain/models/admin_extended_models.dart';
import '../../domain/repositories/admin_extended_repository.dart';

class AdminExtendedRepositoryImpl implements AdminExtendedRepository {
  final ApiClient _apiClient;

  AdminExtendedRepositoryImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  // B. Utilisateurs
  @override
  Future<Result<List<AdminUser>>> getUsers(
      {String? role, String? status, String? search}) async {
    try {
      final qParams = <String, String>{};
      if (role != null && role.isNotEmpty) qParams['role'] = role;
      if (status != null && status.isNotEmpty) qParams['status'] = status;
      if (search != null && search.isNotEmpty) qParams['search'] = search;

      final queryStr =
          qParams.isNotEmpty ? '?${Uri(queryParameters: qParams).query}' : '';
      final res = await _apiClient.get('/admin/users$queryStr');
      final list = (res['data'] as List<dynamic>?)
              ?.map((e) => AdminUser.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      return Success(list);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> suspendUser(String userId,
      {required bool suspended, String? reason}) async {
    try {
      await _apiClient.post(
        '/admin/users/$userId/suspend',
        body: {
          'suspended': suspended,
          if (reason != null) 'reason': reason,
        },
      );
      return const Success(null);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  // E. Demandes
  @override
  Future<Result<List<AdminRequestItem>>> getRequests(
      {String? status, String? search}) async {
    try {
      final qParams = <String, String>{};
      if (status != null && status.isNotEmpty) qParams['status'] = status;
      if (search != null && search.isNotEmpty) qParams['search'] = search;

      final queryStr =
          qParams.isNotEmpty ? '?${Uri(queryParameters: qParams).query}' : '';
      final res = await _apiClient.get('/admin/requests$queryStr');
      final list = (res['data'] as List<dynamic>?)
              ?.map((e) => AdminRequestItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      return Success(list);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> updateRequestStatus(
      String requestId, String status) async {
    try {
      await _apiClient.patch(
        '/admin/requests/$requestId/status',
        body: {'status': status},
      );
      return const Success(null);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  // F. Réclamations
  @override
  Future<Result<List<AdminClaim>>> getClaims(
      {String? status, String? priority, String? search}) async {
    try {
      final qParams = <String, String>{};
      if (status != null && status.isNotEmpty) qParams['status'] = status;
      if (priority != null && priority.isNotEmpty) {
        qParams['priority'] = priority;
      }
      if (search != null && search.isNotEmpty) qParams['search'] = search;

      final queryStr =
          qParams.isNotEmpty ? '?${Uri(queryParameters: qParams).query}' : '';
      final res = await _apiClient.get('/admin/claims$queryStr');
      final list = (res['data'] as List<dynamic>?)
              ?.map((e) => AdminClaim.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      return Success(list);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> updateClaim(
    String claimId, {
    String? status,
    String? decision,
    String? sanctionApplied,
  }) async {
    try {
      await _apiClient.patch(
        '/admin/claims/$claimId',
        body: {
          if (status != null) 'status': status,
          if (decision != null) 'decision': decision,
          if (sanctionApplied != null) 'sanctionApplied': sanctionApplied,
        },
      );
      return const Success(null);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> addClaimNote(String claimId, String content) async {
    try {
      await _apiClient.post(
        '/admin/claims/$claimId/notes',
        body: {'content': content},
      );
      return const Success(null);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  // H. Administrateurs
  @override
  Future<Result<List<AdminUser>>> getAdministrators() async {
    try {
      final res = await _apiClient.get('/admin/administrators');
      final list = (res['data'] as List<dynamic>?)
              ?.map((e) => AdminUser.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      return Success(list);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> createAdministrator({
    required String fullName,
    required String email,
    required String password,
    required String adminRole,
    List<String>? permissions,
  }) async {
    try {
      await _apiClient.post(
        '/admin/administrators',
        body: {
          'fullName': fullName,
          'email': email,
          'password': password,
          'adminRole': adminRole,
          if (permissions != null) 'permissions': permissions,
        },
      );
      return const Success(null);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> updateAdministrator(
    String id, {
    String? adminRole,
    List<String>? permissions,
    bool? isSuspended,
  }) async {
    try {
      await _apiClient.patch(
        '/admin/administrators/$id',
        body: {
          if (adminRole != null) 'adminRole': adminRole,
          if (permissions != null) 'permissions': permissions,
          if (isSuspended != null) 'isSuspended': isSuspended,
        },
      );
      return const Success(null);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteAdministrator(String id) async {
    try {
      await _apiClient.delete('/admin/administrators/$id');
      return const Success(null);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  // I. Logs d'audit
  @override
  Future<Result<List<AdminAuditLogItem>>> getAuditLogs(
      {String? module, String? search}) async {
    try {
      final qParams = <String, String>{};
      if (module != null && module.isNotEmpty) qParams['module'] = module;
      if (search != null && search.isNotEmpty) qParams['search'] = search;

      final queryStr =
          qParams.isNotEmpty ? '?${Uri(queryParameters: qParams).query}' : '';
      final res = await _apiClient.get('/admin/audit-logs$queryStr');
      final list = (res['data'] as List<dynamic>?)
              ?.map(
                  (e) => AdminAuditLogItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      return Success(list);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  // J. Paramètres
  @override
  Future<Result<Map<String, dynamic>>> getSettings() async {
    try {
      final res = await _apiClient.get('/admin/settings');
      return Success(res['data'] as Map<String, dynamic>);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> updateSettings(Map<String, dynamic> settings) async {
    try {
      await _apiClient.put('/admin/settings', body: settings);
      return const Success(null);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }
}
