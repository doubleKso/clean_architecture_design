import 'package:app_logger/app_logger.dart';
import 'package:get_it/get_it.dart';

import '../../config/app_config.dart';
import '../../services/api_service.dart';
import 'dependency_module.dart';
import 'get_it_extensions.dart';

/// Dependency injection module for Network.
class NetworkModule implements DependencyModule {
  const NetworkModule();

  @override
  void register(GetIt getIt) {
    final appConfig = getIt<AppConfig>();

    getIt.putLazySingletonIfAbsent<APIService>(
      () =>
          APIService(logger: getIt<AppLogger>())
            ..init(baseUrl: appConfig.apiBaseUrl),
    );
  }
}
