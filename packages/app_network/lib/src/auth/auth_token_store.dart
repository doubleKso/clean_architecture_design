import 'auth_tokens.dart';

/// Interface for persisting and reading auth tokens.
///
/// Used by [AuthInterceptor] to attach tokens and refresh sessions.
abstract class AuthTokenStore {
  /// Read the current access token, or null if not available.
  Future<String?> readAccessToken();

  /// Read the current refresh token, or null if not available.
  Future<String?> readRefreshToken();

  /// Persist both access and refresh tokens.
  Future<void> saveTokens(AuthTokens tokens);

  /// Clear all stored tokens.
  Future<void> clearTokens();
}
