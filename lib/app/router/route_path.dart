/// Path map with relative path and full path for nested routes.
class _PathMap {
  const _PathMap(this.path, {required this.fullPath});

  /// Relative path segment (e.g., '/otp').
  final String path;

  /// Full absolute path including parent paths (e.g., '/login/otp').
  final String fullPath;

  @override
  String toString() => fullPath;
}

/// Singleton class containing all route paths in the application.
///
/// Usage:
/// ```dart
/// RouterPath.I.login.fullPath  // '/login'
/// RouterPath.I.otp.path        // '/otp'
/// ```
class RouterPath {
  factory RouterPath() {
    return I;
  }

  RouterPath._();

  static final RouterPath I = RouterPath._();

  // ============================================
  // Core
  // ============================================
  final main = const _PathMap('/', fullPath: '/');

  // ============================================
  // Authentication
  // ============================================
  final login = const _PathMap('/login', fullPath: '/login');
  final phone = const _PathMap('/phone', fullPath: '/login/phone');
  final email = const _PathMap('/email', fullPath: '/login/email');
  final otp = const _PathMap('/otp', fullPath: '/login/otp');

  // ============================================
  // App shell tabs
  // ============================================
  final home = const _PathMap('/campaigns', fullPath: '/campaigns');
  final campaigns = const _PathMap('/campaigns', fullPath: '/campaigns');
  final coupons = const _PathMap('/coupons', fullPath: '/coupons');
  final loyalty = const _PathMap('/loyalty', fullPath: '/loyalty');
  final notifications = const _PathMap(
    '/notifications',
    fullPath: '/notifications',
  );
  final more = const _PathMap('/more', fullPath: '/more');

  // ============================================
  // Utility routes
  // ============================================
  final rewardClaim = const _PathMap(
    '/rewards/claim',
    fullPath: '/rewards/claim',
  );
  final devtoolsLogs = const _PathMap(
    '/devtools/logs',
    fullPath: '/devtools/logs',
  );
}

/// Legacy static class for backward compatibility.
/// Prefer RouterPath.I for new code.
class RoutePath {
  static String get login => RouterPath.I.login.fullPath;
  static String get phone => RouterPath.I.phone.fullPath;
  static String get email => RouterPath.I.email.fullPath;
  static String get otp => RouterPath.I.otp.fullPath;
  static String get home => RouterPath.I.home.fullPath;
  static String get campaigns => RouterPath.I.campaigns.fullPath;
  static String get coupons => RouterPath.I.coupons.fullPath;
  static String get loyalty => RouterPath.I.loyalty.fullPath;
  static String get notifications => RouterPath.I.notifications.fullPath;
  static String get more => RouterPath.I.more.fullPath;
  static String get rewardClaim => RouterPath.I.rewardClaim.fullPath;
  static String get devtoolsLogs => RouterPath.I.devtoolsLogs.fullPath;
}
