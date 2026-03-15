import 'package:app_logger/app_logger.dart';
import 'package:get_it/get_it.dart';

import '../../../app/di/modules/dependency_module.dart';
import '../../../app/di/modules/get_it_extensions.dart';
import '../../../app/services/api_service.dart';
import '../../../core/database/app_database.dart';
import '../data/datasources/loyalty_local_data_source.dart';
import '../data/datasources/loyalty_remote_data_source.dart';
import '../data/repositories/loyalty_repository_impl.dart';
import '../domain/repositories/loyalty_repository.dart';
import '../domain/usecases/get_loyalty_entries_use_case.dart';
import '../presentation/bloc/loyalty_list_bloc.dart';

/// Dependency injection module for Loyalty.
class LoyaltyModule implements DependencyModule {
  const LoyaltyModule();

  @override
  void register(GetIt getIt) {
    getIt
      ..putLazySingletonIfAbsent<LoyaltyLocalDataSource>(
        () => LoyaltyLocalDataSourceImpl(getIt<AppDatabase>()),
      )
      ..putLazySingletonIfAbsent<LoyaltyRemoteDataSource>(
        () => LoyaltyRemoteDataSourceImpl(getIt<APIService>()),
      )
      ..putLazySingletonIfAbsent<LoyaltyRepository>(
        () => LoyaltyRepositoryImpl(
          getIt<LoyaltyLocalDataSource>(),
          getIt<LoyaltyRemoteDataSource>(),
          logger: getIt<AppLogger>(),
        ),
      )
      ..putLazySingletonIfAbsent<GetLoyaltyEntriesUseCase>(
        () => GetLoyaltyEntriesUseCase(getIt<LoyaltyRepository>()),
      )
      ..putFactoryIfAbsent<LoyaltyListBloc>(
        () => LoyaltyListBloc(
          getIt<GetLoyaltyEntriesUseCase>(),
          logger: getIt<AppLogger>(),
        ),
      );
  }
}
