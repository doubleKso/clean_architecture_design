/// Keys used in Dio `RequestOptions.extra` for auth-related behaviors.
class NetworkRequestFlags {
  const NetworkRequestFlags._();

  /// Skip attaching auth headers and bypass refresh logic.
  static const String skipAuth = 'skipAuth';

  /// Mark requests that already retried with a fresh token.
  static const String retriedWithFreshToken = 'retriedWithFreshToken';
}
