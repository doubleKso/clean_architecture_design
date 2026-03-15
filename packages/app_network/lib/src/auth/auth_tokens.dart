/// Pair of access/refresh tokens returned by the auth backend.
class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  /// Short-lived access token used for API authorization.
  final String accessToken;

  /// Long-lived refresh token used to mint a new access token.
  final String refreshToken;
}
