import 'package:app_logger/app_logger.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/feature_auth.dart';
import '../../features/campaigns/feature_campaigns.dart';
import '../../features/coupons/feature_coupons.dart';
import '../../features/devtools/feature_devtools.dart';
import '../../features/loyalty/feature_loyalty.dart';
import '../../features/more/feature_more.dart';
import '../../features/notifications/feature_notifications.dart';
import '../../features/rewards/feature_rewards.dart';
import '../../l10n/l10n.dart';
import '../auth/auth_config.dart';
import '../auth/auth_service.dart';
import 'route_path.dart';

/// App Router configuration using go_router.
///
/// Supports:
/// - Mandatory login: All routes require auth, redirect to login if not logged in
/// - Optional login: Only auth routes redirect away when logged in
class AppRouter {
  AppRouter({
    required AuthService authService,
    required AuthConfig authConfig,
    required AppLogger appLogger,
    required bool enableLogDevTools,
  }) : _authService = authService,
       _authConfig = authConfig,
       _appLogger = appLogger,
       _enableLogDevTools = enableLogDevTools;

  final AuthService _authService;
  final AuthConfig _authConfig;
  final AppLogger _appLogger;
  final bool _enableLogDevTools;

  /// Navigator key for accessing navigator state.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Auth routes (redirect away if logged in for mandatory login).
  static final authRoutes = <String>{
    RouterPath.I.login.fullPath,
    RouterPath.I.phone.fullPath,
    RouterPath.I.email.fullPath,
    RouterPath.I.otp.fullPath,
  };

  /// GoRouter instance.
  ///
  /// Refreshes when [AuthService] changes so redirect logic re-evaluates.
  late final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: RouterPath.I.main.fullPath,
    refreshListenable: _authService.authStateNotifier,
    redirect: _guardRoute,
    routes: [
      GoRoute(
        path: RouterPath.I.main.fullPath,
        name: 'main',
        builder: (context, state) => const _MainScreen(),
      ),
      GoRoute(
        path: RouterPath.I.login.fullPath,
        name: 'login',
        builder: (context, state) {
          return AuthEntryPage(from: _readFrom(state.uri));
        },
        routes: [
          GoRoute(
            path: RouterPath.I.phone.path.replaceFirst('/', ''),
            builder: (context, state) {
              return PhoneAuthPage(from: _readFrom(state.uri));
            },
          ),
          GoRoute(
            path: RouterPath.I.email.path.replaceFirst('/', ''),
            builder: (context, state) {
              return EmailLoginPage(from: _readFrom(state.uri));
            },
          ),
          GoRoute(
            path: RouterPath.I.otp.path.replaceFirst('/', ''),
            builder: (context, state) {
              final phoneNumber = state.uri.queryParameters['phone'];
              if (phoneNumber == null || phoneNumber.isEmpty) {
                return _DetailUnavailablePage(
                  title: context.l10n.missingPhoneNumberForOtp,
                );
              }

              return OtpVerifyPage(
                phoneNumber: phoneNumber,
                purpose: _readOtpPurpose(state.uri.queryParameters['purpose']),
                challengeId: state.uri.queryParameters['challengeId'],
                from: _readFrom(state.uri),
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '${RouterPath.I.rewardClaim.fullPath}/:couponId',
        builder: (context, state) {
          final couponId = state.pathParameters['couponId'];
          if (couponId == null || couponId.isEmpty) {
            return _DetailUnavailablePage(
              title: context.l10n.claimRewardUnavailable,
            );
          }

          final coupon = state.extra;
          return ClaimRewardPage(
            couponId: couponId,
            coupon: coupon is Coupon ? coupon : null,
          );
        },
      ),
      if (_enableLogDevTools)
        GoRoute(
          path: RouterPath.I.devtoolsLogs.fullPath,
          builder: (context, state) {
            return LogsDevtoolsPage(logger: _appLogger);
          },
        ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouterPath.I.campaigns.fullPath,
                builder: (context, state) => const CampaignsPage(),
                routes: [
                  GoRoute(
                    path: ':campaignId',
                    builder: (context, state) {
                      final campaign = state.extra;
                      if (campaign is! Campaign) {
                        return _DetailUnavailablePage(
                          title: context.l10n.campaignDetailUnavailable,
                        );
                      }

                      return CampaignDetailPage(campaign: campaign);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouterPath.I.coupons.fullPath,
                builder: (context, state) => const CouponsPage(),
                routes: [
                  GoRoute(
                    path: ':couponId',
                    builder: (context, state) {
                      final coupon = state.extra;
                      if (coupon is! Coupon) {
                        return _DetailUnavailablePage(
                          title: context.l10n.couponDetailUnavailable,
                        );
                      }

                      return CouponDetailPage(coupon: coupon);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouterPath.I.loyalty.fullPath,
                builder: (context, state) => const LoyaltyPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouterPath.I.notifications.fullPath,
                builder: (context, state) => const NotificationsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouterPath.I.more.fullPath,
                builder: (context, state) => const MorePage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  GoRouter get config => router;

  /// Central route guard that delegates to mandatory or optional rules.
  ///
  /// Returns a redirect path or null to allow navigation.
  String? _guardRoute(BuildContext context, GoRouterState state) {
    final isLoggedIn = _authService.isLoggedIn;
    final currentPath = state.matchedLocation;

    if (_authConfig.isMandatoryLogin) {
      return _mandatoryLoginGuard(isLoggedIn, currentPath);
    }

    return _optionalLoginGuard(isLoggedIn, currentPath);
  }

  /// Guard behavior when login is mandatory.
  ///
  /// - Unauthenticated users are redirected to login.
  /// - Auth routes redirect to home when already logged in.
  /// - The root "/" route resolves to login or home.
  String? _mandatoryLoginGuard(bool isLoggedIn, String currentPath) {
    final isAuthRoute = authRoutes.contains(currentPath);

    if (!isLoggedIn && !isAuthRoute && currentPath != RouterPath.I.main.path) {
      return RouterPath.I.login.fullPath;
    }

    if (isLoggedIn && isAuthRoute) {
      return RouterPath.I.home.fullPath;
    }

    if (currentPath == RouterPath.I.main.path) {
      return isLoggedIn
          ? RouterPath.I.home.fullPath
          : RouterPath.I.login.fullPath;
    }

    return null;
  }

  /// Guard behavior when login is optional.
  ///
  /// - Root "/" always goes to home.
  /// - Auth routes redirect to home when already logged in.
  String? _optionalLoginGuard(bool isLoggedIn, String currentPath) {
    if (currentPath == RouterPath.I.main.path) {
      return RouterPath.I.home.fullPath;
    }

    if (isLoggedIn && authRoutes.contains(currentPath)) {
      return RouterPath.I.home.fullPath;
    }

    return null;
  }

  /// Read the "from" query parameter for post-login redirect.
  String? _readFrom(Uri uri) {
    final from = uri.queryParameters['from'];
    if (from == null || from.isEmpty) {
      return null;
    }

    return from;
  }

  /// Convert the OTP purpose string into a strong enum value.
  PhoneOtpPurpose _readOtpPurpose(String? rawValue) {
    if (rawValue == PhoneOtpPurpose.registration.value) {
      return PhoneOtpPurpose.registration;
    }

    return PhoneOtpPurpose.login;
  }
}

/// Main screen - initial "/" entry point.
///
/// Shows a short loading state while resolving initial navigation
/// based on auth config and current login state.
class _MainScreen extends StatefulWidget {
  const _MainScreen();

  @override
  State<_MainScreen> createState() => _MainScreenState();
}

/// State for Main Screen.
class _MainScreenState extends State<_MainScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Defer navigation until the first frame to avoid build-time navigation.
      final authConfig = GetIt.I<AuthConfig>();
      final authService = GetIt.I<AuthService>();
      if (authConfig.isOptionalLogin) {
        context.go(RouterPath.I.home.fullPath);
      } else {
        context.go(
          authService.isLoggedIn
              ? RouterPath.I.home.fullPath
              : RouterPath.I.login.fullPath,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

/// Wrapper widget for protected screens in optional-login apps.
///
/// If the user is not logged in, shows an in-place login prompt instead of
/// redirecting away from the current section.
class LoginRequiredWrapper extends StatelessWidget {
  const LoginRequiredWrapper({
    required this.child,
    this.loginWidget,
    super.key,
  });

  final Widget child;
  final Widget? loginWidget;

  @override
  Widget build(BuildContext context) {
    final authService = GetIt.I<AuthService>();

    return ValueListenableBuilder<bool>(
      valueListenable: authService.authStateNotifier,
      builder: (context, isLoggedIn, _) {
        if (isLoggedIn) {
          return child;
        }
        return loginWidget ?? const _InPlaceLoginScreen();
      },
    );
  }
}

/// Screen for in-place login prompt used by [LoginRequiredWrapper].
class _InPlaceLoginScreen extends StatelessWidget {
  const _InPlaceLoginScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.loginRequiredTitle),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 80, color: Colors.grey),
              const SizedBox(height: 24),
              Text(
                context.l10n.loginRequiredTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.loginRequiredMessage,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    context.go(RouterPath.I.login.fullPath);
                  },
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(context.l10n.authSignInTitle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// App shell that hosts the tab scaffold and navigation shell.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titleForIndex(context, navigationShell.currentIndex)),
      ),
      body: navigationShell,
      bottomNavigationBar: _ShellDestinations(navigationShell: navigationShell),
    );
  }

  /// Title used for the app bar based on the active tab.
  String _titleForIndex(BuildContext context, int index) {
    final l10n = context.l10n;
    switch (index) {
      case 0:
        return l10n.navCampaigns;
      case 1:
        return l10n.navCoupons;
      case 2:
        return l10n.navLoyalty;
      case 3:
        return l10n.navNotifications;
      case 4:
        return l10n.navMore;
      default:
        return l10n.appTitle;
    }
  }
}

/// Bottom navigation destinations for the app shell tabs.
class _ShellDestinations extends StatelessWidget {
  const _ShellDestinations({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return NavigationBar(
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (index) {
        navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        );
      },
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.campaign_outlined),
          label: l10n.navCampaigns,
        ),
        NavigationDestination(
          icon: const Icon(Icons.confirmation_num_outlined),
          label: l10n.navCoupons,
        ),
        NavigationDestination(
          icon: const Icon(Icons.loyalty_outlined),
          label: l10n.navLoyalty,
        ),
        NavigationDestination(
          icon: const Icon(Icons.notifications_outlined),
          label: l10n.navNotifications,
        ),
        NavigationDestination(
          icon: const Icon(Icons.more_horiz),
          label: l10n.navMore,
        ),
      ],
    );
  }
}

/// Simple fallback when a detail page cannot be built from route arguments.
class _DetailUnavailablePage extends StatelessWidget {
  const _DetailUnavailablePage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.unavailableTitle)),
      body: Center(child: Text(title)),
    );
  }
}
