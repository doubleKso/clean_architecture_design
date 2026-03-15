import 'package:app_storage/app_storage.dart';

import 'auth_token_store.dart';
import 'auth_tokens.dart';

/// Secure token store backed by platform secure storage.
///
/// Uses [SecureStorageService] so the actual implementation can vary.
class SecureAuthTokenStore implements AuthTokenStore {
  SecureAuthTokenStore(this._secureStorageService);

  /// Storage key for access tokens.
  static const String accessTokenKey = 'auth.access_token';

  /// Storage key for refresh tokens.
  static const String refreshTokenKey = 'auth.refresh_token';

  final SecureStorageService _secureStorageService;

  /// Remove all persisted tokens.
  @override
  Future<void> clearTokens() async {
    await _secureStorageService.delete(key: accessTokenKey);
    await _secureStorageService.delete(key: refreshTokenKey);
  }

  /// Read the persisted access token.
  @override
  Future<String?> readAccessToken() {
    return _secureStorageService.read(key: accessTokenKey);
  }

  /// Read the persisted refresh token.
  @override
  Future<String?> readRefreshToken() {
    return _secureStorageService.read(key: refreshTokenKey);
  }

  /// Persist access and refresh tokens securely.
  @override
  Future<void> saveTokens(AuthTokens tokens) async {
    await _secureStorageService.write(
      key: accessTokenKey,
      value: tokens.accessToken,
    );
    await _secureStorageService.write(
      key: refreshTokenKey,
      value: tokens.refreshToken,
    );
  }
}
