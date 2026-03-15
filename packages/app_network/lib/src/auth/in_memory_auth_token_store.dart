import 'auth_token_store.dart';
import 'auth_tokens.dart';

/// In-memory token store for short-lived sessions and tests.
///
/// Tokens are lost when the app is terminated.
class InMemoryAuthTokenStore implements AuthTokenStore {
  String? _accessToken;
  String? _refreshToken;

  /// Clear all cached tokens from memory.
  @override
  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
  }

  /// Read the cached access token.
  @override
  Future<String?> readAccessToken() async {
    return _accessToken;
  }

  /// Read the cached refresh token.
  @override
  Future<String?> readRefreshToken() async {
    return _refreshToken;
  }

  /// Cache new tokens in memory.
  @override
  Future<void> saveTokens(AuthTokens tokens) async {
    _accessToken = tokens.accessToken;
    _refreshToken = tokens.refreshToken;
  }
}
