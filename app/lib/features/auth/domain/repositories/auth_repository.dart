import '../../../../core/errors/result.dart';
import '../models/user.dart';

abstract class AuthRepository {
  Future<Result<User>> login({required String email, required String password});
  Future<Result<User>> register({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    required String role,
    String? specialty,
    String? city,
    String? categoryId,
  });
  Future<Result<void>> logout();
  Future<Result<User>> getCurrentUser();
  Future<bool> hasValidToken();
  Future<Result<User>> updateProfile(
      {String? fullName, String? phone, String? profilePicture});
  Future<Result<void>> changePassword(
      {required String currentPassword, required String newPassword});

  /// Forgotten password, step 1: emails a 6-digit code to the account.
  Future<Result<void>> requestPasswordReset({required String email});

  /// Step 2 (optional): checks the code before asking for a new password.
  Future<Result<void>> verifyResetCode(
      {required String email, required String code});

  /// Step 3: sets the new password (all sessions are revoked server-side).
  Future<Result<void>> resetPassword(
      {required String email,
      required String code,
      required String newPassword});
}
