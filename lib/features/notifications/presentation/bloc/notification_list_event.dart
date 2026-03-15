import 'package:equatable/equatable.dart';

/// Event for Notification List.
sealed class NotificationListEvent extends Equatable {
  const NotificationListEvent();

  @override
  List<Object?> get props => [];
}

/// Represents Notification List Requested.
final class NotificationListRequested extends NotificationListEvent {
  const NotificationListRequested();
}

/// Represents Notification Marked As Read.
final class NotificationMarkedAsRead extends NotificationListEvent {
  const NotificationMarkedAsRead(this.notificationId);

  final String notificationId;

  @override
  List<Object?> get props => [notificationId];
}
