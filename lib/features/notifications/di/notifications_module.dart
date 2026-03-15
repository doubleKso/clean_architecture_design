import 'package:app_logger/app_logger.dart';
import 'package:get_it/get_it.dart';

import '../../../app/di/modules/dependency_module.dart';
import '../../../app/di/modules/get_it_extensions.dart';
import '../../../app/services/api_service.dart';
import '../../../core/database/app_database.dart';
import '../data/datasources/notification_local_data_source.dart';
import '../data/datasources/notification_remote_data_source.dart';
import '../data/repositories/notification_repository_impl.dart';
import '../domain/repositories/notification_repository.dart';
import '../domain/usecases/get_notifications_use_case.dart';
import '../domain/usecases/mark_notification_as_read_use_case.dart';
import '../presentation/bloc/notification_list_bloc.dart';

/// Dependency injection module for Notifications.
class NotificationsModule implements DependencyModule {
  const NotificationsModule();

  @override
  void register(GetIt getIt) {
    getIt
      ..putLazySingletonIfAbsent<NotificationLocalDataSource>(
        () => NotificationLocalDataSourceImpl(getIt<AppDatabase>()),
      )
      ..putLazySingletonIfAbsent<NotificationRemoteDataSource>(
        () => NotificationRemoteDataSourceImpl(getIt<APIService>()),
      )
      ..putLazySingletonIfAbsent<NotificationRepository>(
        () => NotificationRepositoryImpl(
          getIt<NotificationLocalDataSource>(),
          getIt<NotificationRemoteDataSource>(),
          logger: getIt<AppLogger>(),
        ),
      )
      ..putLazySingletonIfAbsent<GetNotificationsUseCase>(
        () => GetNotificationsUseCase(getIt<NotificationRepository>()),
      )
      ..putLazySingletonIfAbsent<MarkNotificationAsReadUseCase>(
        () => MarkNotificationAsReadUseCase(getIt<NotificationRepository>()),
      )
      ..putFactoryIfAbsent<NotificationListBloc>(
        () => NotificationListBloc(
          getIt<GetNotificationsUseCase>(),
          getIt<MarkNotificationAsReadUseCase>(),
          logger: getIt<AppLogger>(),
        ),
      );
  }
}
