import '../../../../app/services/api_service.dart';

import '../models/user_notification_model.dart';

/// Remote data source for Notification.
abstract class NotificationRemoteDataSource {
  Future<List<UserNotificationModel>> getNotifications();

  Future<void> markAsRead(String id);
}

/// Remote data source implementation for Notification.
class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  NotificationRemoteDataSourceImpl(this._apiService);

  final APIService _apiService;

  @override
  Future<List<UserNotificationModel>> getNotifications() async {
    final payload = await _apiService.getList('/notifications');
    return payload.map(UserNotificationModel.fromJson).toList(growable: false);
  }

  @override
  Future<void> markAsRead(String id) {
    return _apiService.patchVoid('/notifications/$id/read');
  }
}
