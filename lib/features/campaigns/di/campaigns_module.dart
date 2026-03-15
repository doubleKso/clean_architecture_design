import 'package:app_logger/app_logger.dart';
import 'package:get_it/get_it.dart';

import '../../../app/di/modules/dependency_module.dart';
import '../../../app/di/modules/get_it_extensions.dart';
import '../../../app/services/api_service.dart';
import '../../../core/database/app_database.dart';
import '../data/datasources/campaign_local_data_source.dart';
import '../data/datasources/campaign_remote_data_source.dart';
import '../data/repositories/campaign_repository_impl.dart';
import '../domain/repositories/campaign_repository.dart';
import '../domain/usecases/get_campaigns_use_case.dart';
import '../presentation/bloc/campaign_list_bloc.dart';

/// Dependency injection module for Campaigns.
class CampaignsModule implements DependencyModule {
  const CampaignsModule();

  @override
  void register(GetIt getIt) {
    getIt
      ..putLazySingletonIfAbsent<CampaignLocalDataSource>(
        () => CampaignLocalDataSourceImpl(getIt<AppDatabase>()),
      )
      ..putLazySingletonIfAbsent<CampaignRemoteDataSource>(
        () => CampaignRemoteDataSourceImpl(getIt<APIService>()),
      )
      ..putLazySingletonIfAbsent<CampaignRepository>(
        () => CampaignRepositoryImpl(
          getIt<CampaignLocalDataSource>(),
          getIt<CampaignRemoteDataSource>(),
          logger: getIt<AppLogger>(),
        ),
      )
      ..putLazySingletonIfAbsent<GetCampaignsUseCase>(
        () => GetCampaignsUseCase(getIt<CampaignRepository>()),
      )
      ..putFactoryIfAbsent<CampaignListBloc>(
        () => CampaignListBloc(
          getIt<GetCampaignsUseCase>(),
          logger: getIt<AppLogger>(),
        ),
      );
  }
}
