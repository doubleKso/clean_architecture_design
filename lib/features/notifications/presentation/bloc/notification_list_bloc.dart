import 'package:app_core/app_core.dart';
import 'package:app_logger/app_logger.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/user_notification.dart';
import '../../domain/usecases/get_notifications_use_case.dart';
import '../../domain/usecases/mark_notification_as_read_use_case.dart';
import 'notification_list_event.dart';
import 'notification_list_state.dart';

/// BLoC for Notification List state and events.
class NotificationListBloc
    extends ResultBloc<NotificationListEvent, NotificationListState>
    with LoggerMixin {
  NotificationListBloc(
    this._getNotificationsUseCase,
    this._markNotificationAsReadUseCase, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger(enabled: false),
       super(const NotificationListState()) {
    on<NotificationListRequested>(_onNotificationListRequested);
    on<NotificationMarkedAsRead>(_onNotificationMarkedAsRead);
  }

  final GetNotificationsUseCase _getNotificationsUseCase;
  final MarkNotificationAsReadUseCase _markNotificationAsReadUseCase;
  final AppLogger _logger;

  @override
  AppLogger get logger => _logger;

  @override
  LogContext get logContext => const LogContext('NotificationBloc');

  Future<void> _onNotificationListRequested(
    NotificationListRequested event,
    Emitter<NotificationListState> emit,
  ) async {
    log.info('Notification list requested');
    await executeResult(
      emit: emit,
      loadingState: state.copyWith(status: NotificationListStatus.loading),
      request: () => _getNotificationsUseCase(const NoParams()),
      onFailure: (failure) {
        log.warning('Failed to load notification list: ${failure.message}');
        return state.copyWith(
          status: NotificationListStatus.failure,
          errorMessage: failure.message,
        );
      },
      onSuccess: (notifications) {
        log.info('Notification list loaded (${notifications.length} items)');
        return state.copyWith(
          status: NotificationListStatus.success,
          notifications: notifications,
        );
      },
    );
  }

  Future<void> _onNotificationMarkedAsRead(
    NotificationMarkedAsRead event,
    Emitter<NotificationListState> emit,
  ) async {
    log.debug('Mark notification as read requested: ${event.notificationId}');
    final updatedNotifications = state.notifications
        .map(
          (notification) =>
              _markEntityAsRead(notification, event.notificationId),
        )
        .toList(growable: false);

    emit(state.copyWith(notifications: updatedNotifications));

    final result = await _markNotificationAsReadUseCase(
      MarkNotificationAsReadParams(event.notificationId),
    );

    emitResult(
      result,
      emit,
      onFailure: (failure) {
        log.warning('Failed to mark notification as read: ${failure.message}');
        return state.copyWith(
          status: NotificationListStatus.failure,
          errorMessage: failure.message,
        );
      },
      onSuccess: (_) {
        log.info('Marked notification as read: ${event.notificationId}');
        return state;
      },
    );
  }

  UserNotification _markEntityAsRead(UserNotification entity, String id) {
    if (entity.id != id || entity.isRead) {
      return entity;
    }

    return entity.copyWith(isRead: true);
  }
}
