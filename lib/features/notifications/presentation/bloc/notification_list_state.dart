import 'package:equatable/equatable.dart';

import '../../domain/entities/user_notification.dart';

/// Supported Notification List Status values.
enum NotificationListStatus { initial, loading, success, failure }

/// State for Notification List.
class NotificationListState extends Equatable {
  const NotificationListState({
    this.status = NotificationListStatus.initial,
    this.notifications = const <UserNotification>[],
    this.errorMessage,
  });

  final NotificationListStatus status;
  final List<UserNotification> notifications;
  final String? errorMessage;

  NotificationListState copyWith({
    NotificationListStatus? status,
    List<UserNotification>? notifications,
    String? errorMessage,
  }) {
    return NotificationListState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, notifications, errorMessage];
}
