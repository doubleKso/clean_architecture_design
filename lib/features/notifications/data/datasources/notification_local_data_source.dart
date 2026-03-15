import 'package:app_core/app_core.dart';

import '../../../../core/database/app_database.dart';
import '../models/user_notification_model.dart';

/// Local data source for Notification.
abstract class NotificationLocalDataSource {
  Future<List<UserNotificationModel>> getNotifications();

  Future<void> saveNotifications(List<UserNotificationModel> notifications);

  Future<void> markAsRead(String id);

  Future<void> seedSampleDataIfEmpty();
}

/// Local data source implementation for Notification.
class NotificationLocalDataSourceImpl implements NotificationLocalDataSource {
  NotificationLocalDataSourceImpl(this._database);

  final AppDatabase _database;

  @override
  Future<List<UserNotificationModel>> getNotifications() async {
    try {
      final records = await _database.appNotificationDao.getAllNotifications();
      return records
          .map(UserNotificationModel.fromRecord)
          .toList(growable: false);
    } catch (error) {
      throw CacheException(
        'Failed to read notifications from local cache: $error',
      );
    }
  }

  @override
  Future<void> saveNotifications(
    List<UserNotificationModel> notifications,
  ) async {
    try {
      for (final notification in notifications) {
        await _database.appNotificationDao.upsertNotification(
          notification.toCompanion(),
        );
      }
    } catch (error) {
      throw CacheException(
        'Failed to save notifications to local cache: $error',
      );
    }
  }

  @override
  Future<void> markAsRead(String id) async {
    try {
      await _database.appNotificationDao.markAsRead(id);
    } catch (error) {
      throw CacheException(
        'Failed to mark notification as read locally: $error',
      );
    }
  }

  @override
  Future<void> seedSampleDataIfEmpty() async {
    try {
      final records = await _database.appNotificationDao.getAllNotifications();
      if (records.isNotEmpty) {
        return;
      }

      final now = DateTime.now();
      final samples = <UserNotificationModel>[
        UserNotificationModel(
          id: 'ntf-001',
          title: 'Campaign update',
          body: 'Enjoy Your Ramen Campaign has been extended.',
          createdAt: now.subtract(const Duration(hours: 6)),
          isRead: false,
        ),
        UserNotificationModel(
          id: 'ntf-002',
          title: 'New coupon available',
          body: 'You received a 3,000 MMK coupon.',
          createdAt: now.subtract(const Duration(days: 1)),
          isRead: false,
        ),
        UserNotificationModel(
          id: 'ntf-003',
          title: 'Points added',
          body: '250 points were added to your account.',
          createdAt: now.subtract(const Duration(days: 2)),
          isRead: true,
        ),
      ];

      for (final sample in samples) {
        await _database.appNotificationDao.upsertNotification(
          sample.toCompanion(),
        );
      }
    } catch (error) {
      throw CacheException(
        'Failed to seed notifications in local cache: $error',
      );
    }
  }
}
