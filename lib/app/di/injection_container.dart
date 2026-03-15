import 'package:app_logger/app_logger.dart';
import 'package:app_storage/app_storage.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/di/auth_module.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_event.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/campaigns/data/datasources/campaign_local_data_source.dart';
import '../../features/campaigns/di/campaigns_module.dart';
import '../../features/coupons/data/datasources/coupon_local_data_source.dart';
import '../../features/coupons/di/coupons_module.dart';
import '../../features/loyalty/data/datasources/loyalty_local_data_source.dart';
import '../../features/loyalty/di/loyalty_module.dart';
import '../../features/notifications/data/datasources/notification_local_data_source.dart';
import '../../features/notifications/di/notifications_module.dart';
import '../auth/auth_service.dart';
import '../config/app_config.dart';
import '../router/app_router.dart';
import '../services/api_service.dart';
import 'modules/app_core_module.dart';
import 'modules/dependency_module.dart';
import 'modules/network_module.dart';
import 'modules/router_module.dart';

final GetIt getIt = GetIt.instance;

/// Configure app dependencies and cross-module wiring.
///
/// Also wires auth state changes into APIService headers and auth guards.
Future<void> configureDependencies({
  required AppConfig appConfig,
  required AppLogger appLogger,
}) async {
  if (getIt.isRegistered<AppRouter>()) {
    return;
  }

  final sharedPreferencesService = await SharedPreferencesService.create();

  final modules = <DependencyModule>[
    AppCoreModule(
      appConfig: appConfig,
      appLogger: appLogger,
      sharedPreferencesService: sharedPreferencesService,
    ),
    const NetworkModule(),
    const AuthModule(),
    const CampaignsModule(),
    const CouponsModule(),
    const LoyaltyModule(),
    const NotificationsModule(),
    const RouterModule(),
  ];

  for (final module in modules) {
    await module.register(getIt);
  }

  final authService = getIt<AuthService>();
  final apiService = getIt<APIService>();
  final authBloc = getIt<AuthBloc>();

  await authService.init();

  apiService.addInterceptor(
    AuthInterceptor(authService: authService, apiService: apiService),
  );

  apiService.setBearerToken(await authService.getToken());

  /// Sync the API bearer token with the latest auth session.
  void syncAuthToken(AuthState state) {
    final token = state.session?.accessToken;
    if (token != null && token.isNotEmpty) {
      apiService.setBearerToken(token);
      return;
    }

    if (state.status == AuthStatus.unauthenticated ||
        state.status == AuthStatus.failure) {
      apiService.setBearerToken(null);
    }
  }

  syncAuthToken(authBloc.state);
  authBloc.stream.listen(syncAuthToken);

  authBloc.add(const AppStarted());
}

/// Seed local sample data when enabled via [AppConfig].
Future<void> seedLocalSampleData() async {
  if (!getIt.isRegistered<AppConfig>()) {
    return;
  }

  final appConfig = getIt<AppConfig>();
  if (!appConfig.enableSampleSeedData) {
    return;
  }

  await getIt<CampaignLocalDataSource>().seedSampleDataIfEmpty();
  await getIt<CouponLocalDataSource>().seedSampleDataIfEmpty();
  await getIt<LoyaltyLocalDataSource>().seedSampleDataIfEmpty();
  await getIt<NotificationLocalDataSource>().seedSampleDataIfEmpty();
}
