import 'package:app_logger/app_logger.dart';
import 'package:app_network/app_network.dart';
import 'package:app_storage/app_storage.dart';
import 'package:get_it/get_it.dart';

import '../../../core/database/app_database.dart';
import '../../auth/auth_config.dart';
import '../../config/app_config.dart';
import '../../config/app_locale_controller.dart';
import '../../config/auth_gate_mode.dart';
import 'dependency_module.dart';
import 'get_it_extensions.dart';

/// Dependency injection module for App Core.
class AppCoreModule implements DependencyModule {
  const AppCoreModule({
    required this.appConfig,
    required this.appLogger,
    required this.sharedPreferencesService,
  });

  final AppConfig appConfig;
  final AppLogger appLogger;
  final SharedPreferencesService sharedPreferencesService;

  @override
  void register(GetIt getIt) {
    getIt
      ..putSingletonIfAbsent<AppConfig>(appConfig)
      ..putSingletonIfAbsent<AppLogger>(appLogger)
      ..putSingletonIfAbsent<SharedPreferencesService>(sharedPreferencesService)
      ..putSingletonIfAbsent<AppLocaleController>(
        AppLocaleController(sharedPreferencesService),
      )
      ..putSingletonIfAbsent<AuthConfig>(_resolveAuthConfig(appConfig))
      ..putLazySingletonIfAbsent<AppDatabase>(AppDatabase.new)
      ..putLazySingletonIfAbsent<SecureStorageService>(
        FlutterSecureStorageService.new,
      )
      ..putLazySingletonIfAbsent<AuthTokenStore>(
        () => SecureAuthTokenStore(getIt<SecureStorageService>()),
      );
  }

  AuthConfig _resolveAuthConfig(AppConfig appConfig) {
    switch (appConfig.authGateMode) {
      case AuthGateMode.required:
        return AuthConfigs.mandatoryLogin;
      case AuthGateMode.optional:
      case AuthGateMode.rewardsOnly:
        return AuthConfigs.optionalLogin;
    }
  }
}
