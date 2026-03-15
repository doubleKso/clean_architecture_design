import 'package:app_core/app_core.dart';

import '../entities/user_notification.dart';
import '../repositories/notification_repository.dart';

/// Use case for Get Notifications.
class GetNotificationsUseCase
    implements UseCase<List<UserNotification>, NoParams> {
  const GetNotificationsUseCase(this._repository);

  final NotificationRepository _repository;

  @override
  Future<Result<List<UserNotification>>> call(NoParams params) {
    return _repository.getNotifications();
  }
}
