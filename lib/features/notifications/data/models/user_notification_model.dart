import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/user_notification.dart';

/// Data model for User Notification.
class UserNotificationModel extends UserNotification {
  const UserNotificationModel({
    required super.id,
    required super.title,
    required super.body,
    required super.createdAt,
    required super.isRead,
  });

  factory UserNotificationModel.fromRecord(AppNotificationRecord record) {
    return UserNotificationModel(
      id: record.id,
      title: record.title,
      body: record.body,
      createdAt: record.createdAt,
      isRead: record.isRead,
    );
  }

  factory UserNotificationModel.fromJson(Map<String, dynamic> json) {
    return UserNotificationModel(
      id: _asString(json['id']),
      title: _asString(json['title']),
      body: _asString(json['body']),
      createdAt: _asDateTime(json['createdAt']),
      isRead: _asBool(json['isRead']),
    );
  }

  AppNotificationRecordsCompanion toCompanion() {
    return AppNotificationRecordsCompanion.insert(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      isRead: Value(isRead),
    );
  }

  static String _asString(dynamic value) {
    return value?.toString() ?? '';
  }

  static bool _asBool(dynamic value) {
    if (value is bool) {
      return value;
    }

    return value?.toString().toLowerCase() == 'true';
  }

  static DateTime _asDateTime(dynamic value) {
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }

    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }

    return DateTime.now();
  }
}
