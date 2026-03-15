import 'dart:async';

import 'package:app_logger/app_logger.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/domain/usecases/refresh_session_use_case.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_event.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../router/app_router.dart';
import '../router/route_path.dart';
import '../router/router_service.dart';
import 'auth_config.dart';

/// Auth service that bridges AuthBloc state into routing decisions.
///
/// Responsibilities:
/// - Track logged-in state for routing guards.
/// - Expose access token for API requests.
/// - Refresh tokens on demand.
/// - Redirect to login when required.
class AuthService with LoggerMixin {
  AuthService({
    required AuthLocalDataSource authLocalDataSource,
    required AuthConfig authConfig,
    required RefreshSessionUseCase refreshSessionUseCase,
    required AuthBloc authBloc,
    AppLogger? logger,
  }) : _authLocalDataSource = authLocalDataSource,
       _authConfig = authConfig,
       _refreshSessionUseCase = refreshSessionUseCase,
       _authBloc = authBloc,
       _logger = logger ?? AppLogger(enabled: false) {
    _updateFromState(_authBloc.state);
    _subscription = _authBloc.stream.listen(_updateFromState);
  }

  final AuthLocalDataSource _authLocalDataSource;
  final AuthConfig _authConfig;
  final RefreshSessionUseCase _refreshSessionUseCase;
  final AuthBloc _authBloc;
  final AppLogger _logger;

  @override
  AppLogger get logger => _logger;

  @override
  LogContext get logContext => const LogContext('AuthService');

  bool _cachedIsLoggedIn = false;
  StreamSubscription<AuthState>? _subscription;

  /// Notifies listeners when auth state changes.
  ///
  /// Used by GoRouter to refresh routing guards.
  final ValueNotifier<bool> authStateNotifier = ValueNotifier<bool>(false);

  /// Check if user is logged in (fast sync check from in-memory cache).
  bool get isLoggedIn => _cachedIsLoggedIn;

  /// Get auth configuration.
  AuthConfig get config => _authConfig;

  /// Get current access token from storage.
  ///
  /// Useful for bootstrapping API headers on app start.
  Future<String?> getToken() => _authLocalDataSource.readAccessToken();

  /// Initialize auth service - call at app startup.
  ///
  /// Syncs the current AuthBloc state into the cached flags and notifier.
  Future<void> init() async {
    _updateFromState(_authBloc.state);
  }

  /// Logout and clear auth data via AuthBloc.
  ///
  /// When login is mandatory, this also redirects to login and optionally
  /// shows a session-expired notice.
  Future<void> logout({bool sessionExpired = false}) async {
    _authBloc.add(LoggedOut(revokeRemote: !sessionExpired));

    if (_authConfig.isMandatoryLogin) {
      _navigateToLogin(sessionExpired: sessionExpired);
    }
  }

  /// Handle a 401 unauthorized response by logging out and redirecting.
  Future<void> handleUnauthorized() async {
    await logout(sessionExpired: true);
  }

  /// Attempt to refresh the access token using the stored refresh token.
  ///
  /// Returns true if refresh succeeded and new tokens are saved.
  /// On failure, emits [SessionExpired] so the UI can react.
  Future<bool> refreshAccessToken() async {
    try {
      final storedRefreshToken = await _authLocalDataSource.readRefreshToken();
      if (storedRefreshToken == null || storedRefreshToken.isEmpty) {
        return false;
      }

      final result = await _refreshSessionUseCase(
        RefreshSessionParams(storedRefreshToken),
      );

      return result.fold(
        (failure) {
          log.warning('Token refresh failed: ${failure.message}');
          _authBloc.add(const SessionExpired());
          return false;
        },
        (tokens) async {
          await _authLocalDataSource.saveTokens(tokens);
          return true;
        },
      );
    } catch (error) {
      log.error('Token refresh failed', error: error);
      _authBloc.add(const SessionExpired());
      return false;
    }
  }

  /// Dispose resources.
  void dispose() {
    _subscription?.cancel();
    authStateNotifier.dispose();
  }

  /// Update cached login state and notify listeners if changed.
  void _updateFromState(AuthState state) {
    final isLoggedIn =
        state.status == AuthStatus.authenticated &&
        (state.session?.isAuthenticated ?? false);
    if (_cachedIsLoggedIn == isLoggedIn) {
      return;
    }

    _cachedIsLoggedIn = isLoggedIn;
    authStateNotifier.value = isLoggedIn;
  }

  /// Navigate to login if possible and optionally show a session message.
  ///
  /// Uses the global navigator key, and skips navigation if already on
  /// an auth route to avoid loops.
  void _navigateToLogin({bool sessionExpired = false}) {
    try {
      final context = AppRouter.navigatorKey.currentContext;
      if (context == null) {
        return;
      }

      final currentPath = GoRouterState.of(context).uri.path;
      if (AppRouter.authRoutes.contains(currentPath)) {
        return;
      }

      RouterService.of(
        context,
      ).push(RouterPath.I.login.fullPath, redirect: true);

      if (sessionExpired) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session expired. Please login again.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (_) {
      // Silently fail if navigation is not possible.
    }
  }
}
