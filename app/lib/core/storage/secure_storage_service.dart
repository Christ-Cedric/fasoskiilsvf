import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions:
                  IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );

  static const String _keyAccessToken = 'access_token';
  static const String _keyRefreshToken = 'refresh_token';

  /// Writes are sequential on purpose: on the web, the first write of a fresh
  /// origin generates the encryption key. Two parallel writes would each
  /// generate their own key, only one would be kept, and the other value
  /// could never be decrypted again (the app then stays stuck on the splash).
  Future<void> saveTokens(
      {required String accessToken, required String refreshToken}) async {
    await _storage.write(key: _keyAccessToken, value: accessToken);
    await _storage.write(key: _keyRefreshToken, value: refreshToken);
  }

  Future<String?> getAccessToken() => _safeRead(_keyAccessToken);

  Future<String?> getRefreshToken() => _safeRead(_keyRefreshToken);

  Future<void> clearTokens() async {
    try {
      await _storage.delete(key: _keyAccessToken);
      await _storage.delete(key: _keyRefreshToken);
    } catch (e) {
      debugPrint('SecureStorage: clearTokens failed ($e), wiping storage');
      await _wipe();
    }
  }

  /// A value that cannot be read (corrupted keychain/keystore, lost web
  /// encryption key, ...) is treated as "no session": storage is wiped so the
  /// user simply signs in again instead of the app hanging.
  /// `catch (e)` and not `on Exception`: on the web the browser throws a
  /// JavaScript `OperationError`, which is not a Dart [Exception].
  Future<String?> _safeRead(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      debugPrint('SecureStorage: unreadable "$key" ($e), wiping storage');
      await _wipe();
      return null;
    }
  }

  Future<void> _wipe() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      debugPrint('SecureStorage: deleteAll failed ($e)');
    }
  }
}
