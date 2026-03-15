import 'package:app_logger/app_logger.dart';
import 'package:get_it/get_it.dart';

import '../../../app/di/modules/dependency_module.dart';
import '../../../app/di/modules/get_it_extensions.dart';
import '../../../app/services/api_service.dart';
import '../../../core/database/app_database.dart';
import '../data/datasources/coupon_local_data_source.dart';
import '../data/datasources/coupon_remote_data_source.dart';
import '../data/repositories/coupon_repository_impl.dart';
import '../domain/repositories/coupon_repository.dart';
import '../domain/usecases/get_coupons_use_case.dart';
import '../presentation/bloc/coupon_list_bloc.dart';

/// Dependency injection module for Coupons.
class CouponsModule implements DependencyModule {
  const CouponsModule();

  @override
  void register(GetIt getIt) {
    getIt
      ..putLazySingletonIfAbsent<CouponLocalDataSource>(
        () => CouponLocalDataSourceImpl(getIt<AppDatabase>()),
      )
      ..putLazySingletonIfAbsent<CouponRemoteDataSource>(
        () => CouponRemoteDataSourceImpl(getIt<APIService>()),
      )
      ..putLazySingletonIfAbsent<CouponRepository>(
        () => CouponRepositoryImpl(
          getIt<CouponLocalDataSource>(),
          getIt<CouponRemoteDataSource>(),
          logger: getIt<AppLogger>(),
        ),
      )
      ..putLazySingletonIfAbsent<GetCouponsUseCase>(
        () => GetCouponsUseCase(getIt<CouponRepository>()),
      )
      ..putFactoryIfAbsent<CouponListBloc>(
        () => CouponListBloc(
          getIt<GetCouponsUseCase>(),
          logger: getIt<AppLogger>(),
        ),
      );
  }
}
