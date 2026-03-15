import 'package:app_core/app_core.dart';

import '../entities/user_notification.dart';

/// Repository for Notification.
abstract class NotificationRepository {
  Future<Result<List<UserNotification>>> getNotifications();

  Future<Result<void>> markAsRead(String id);
}
