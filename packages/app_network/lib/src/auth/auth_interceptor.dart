import 'dart:async';

import 'package:dio/dio.dart';

import 'auth_token_store.dart';
import 'auth_tokens.dart';
import 'network_request_flags.dart';

/// Delegate that refreshes tokens using a refresh token.
typedef RefreshTokensDelegate =
    Future<AuthTokens?> Function(String refreshToken);

/// Dio interceptor that injects auth tokens and refreshes on 401/unauthorized.
///
/// Behavior:
/// - Adds `Authorization: Bearer <token>` on outgoing requests.
/// - On unauthorized responses, attempts a single refresh and retries once.
/// - If refresh fails, clears stored tokens and triggers [onSessionExpired].
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio dio,
    required AuthTokenStore tokenStore,
    this.refreshTokens,
    this.onSessionExpired,
    Set<int>? unauthorizedStatusCodes,
  }) : _dio = dio,
       _tokenStore = tokenStore,
       _unauthorizedStatusCodes = unauthorizedStatusCodes ?? const <int>{401};

  final Dio _dio;
  final AuthTokenStore _tokenStore;
  final RefreshTokensDelegate? refreshTokens;
  final Future<void> Function()? onSessionExpired;
  final Set<int> _unauthorizedStatusCodes;

  Completer<AuthTokens?>? _refreshCompleter;

  /// Attach the current access token unless explicitly skipped.
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Allow specific calls (login, refresh) to bypass auth handling.
    final shouldSkipAuth = options.extra[NetworkRequestFlags.skipAuth] == true;
    if (shouldSkipAuth) {
      handler.next(options);
      return;
    }

    final accessToken = await _tokenStore.readAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    handler.next(options);
  }

  /// Handle unauthorized responses by refreshing and retrying once.
  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final requestOptions = err.requestOptions;
    final shouldSkipAuth =
        requestOptions.extra[NetworkRequestFlags.skipAuth] == true;
    final hasRetried =
        requestOptions.extra[NetworkRequestFlags.retriedWithFreshToken] == true;
    final statusCode = err.response?.statusCode;
    final canHandleUnauthorized =
        statusCode != null && _unauthorizedStatusCodes.contains(statusCode);

    if (shouldSkipAuth ||
        hasRetried ||
        !canHandleUnauthorized ||
        refreshTokens == null) {
      handler.next(err);
      return;
    }

    final refreshToken = await _tokenStore.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _expireSession();
      handler.next(err);
      return;
    }

    final refreshedTokens = await _refreshOnce(refreshToken);
    if (refreshedTokens == null) {
      await _expireSession();
      handler.next(err);
      return;
    }

    await _tokenStore.saveTokens(refreshedTokens);

    final retriedRequestOptions = _buildRetriedRequestOptions(
      requestOptions,
      refreshedTokens.accessToken,
    );

    try {
      final response = await _dio.fetch<dynamic>(retriedRequestOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// Ensure only one refresh is in flight; others await the same result.
  Future<AuthTokens?> _refreshOnce(String refreshToken) async {
    final activeCompleter = _refreshCompleter;
    if (activeCompleter != null) {
      return activeCompleter.future;
    }

    final completer = Completer<AuthTokens?>();
    _refreshCompleter = completer;

    try {
      final refreshedTokens = await refreshTokens!(refreshToken);
      completer.complete(refreshedTokens);
    } catch (_) {
      completer.complete(null);
    } finally {
      _refreshCompleter = null;
    }

    return completer.future;
  }

  /// Clone the original request with a new Authorization header and retry flag.
  RequestOptions _buildRetriedRequestOptions(
    RequestOptions original,
    String accessToken,
  ) {
    final headers = Map<String, dynamic>.from(original.headers)
      ..['Authorization'] = 'Bearer $accessToken';
    final extra = Map<String, dynamic>.from(original.extra)
      ..[NetworkRequestFlags.retriedWithFreshToken] = true;

    return original.copyWith(headers: headers, extra: extra);
  }

  /// Clear stored tokens and notify listeners that the session expired.
  Future<void> _expireSession() async {
    await _tokenStore.clearTokens();
    await onSessionExpired?.call();
  }
}
