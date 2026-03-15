import 'package:app_core/app_core.dart';
import 'package:app_logger/app_logger.dart';

import '../../domain/entities/user_notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_local_data_source.dart';
import '../datasources/notification_remote_data_source.dart';

/// Repository implementation for Notification.
class NotificationRepositoryImpl
    with LoggerMixin
    implements NotificationRepository {
  NotificationRepositoryImpl(
    this._localDataSource,
    this._remoteDataSource, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger(enabled: false);

  final NotificationLocalDataSource _localDataSource;
  final NotificationRemoteDataSource _remoteDataSource;
  final AppLogger _logger;

  @override
  AppLogger get logger => _logger;

  @override
  LogContext get logContext => const LogContext('NotificationRepo');

  @override
  Future<Result<List<UserNotification>>> getNotifications() async {
    try {
      log.debug('Loading notifications from local cache');
      final localItems = await _localDataSource.getNotifications();

      try {
        log.debug('Syncing notifications from remote source');
        await _syncFromRemote();
        final syncedItems = await _localDataSource.getNotifications();
        log.info(
          'Loaded ${syncedItems.length} notifications from synced cache',
        );
        return Result.success(syncedItems);
      } catch (error) {
        if (localItems.isNotEmpty) {
          log.warning(
            'Remote sync failed, fallback to ${localItems.length} cached notifications',
          );
          return Result.success(localItems);
        }

        log.error(
          'Remote sync failed and no cached notifications',
          error: error,
        );
        return Result.failure(FailureMapper.from(error));
      }
    } catch (error) {
      log.error('Failed to load notifications from cache', error: error);
      return Result.failure(FailureMapper.from(error));
    }
  }

  @override
  Future<Result<void>> markAsRead(String id) async {
    try {
      log.debug('Marking notification as read: $id');
      await _localDataSource.markAsRead(id);

      try {
        await _remoteDataSource.markAsRead(id);
      } catch (_) {
        log.warning('Remote markAsRead sync failed for notification: $id');
        // Keep local state as source of truth when remote sync fails.
      }

      log.info('Notification marked as read: $id');
      return Result<void>.success(null);
    } catch (error) {
      log.error('Failed to mark notification as read: $id', error: error);
      return Result.failure(FailureMapper.from(error));
    }
  }

  Future<void> _syncFromRemote() async {
    final remoteItems = await _remoteDataSource.getNotifications();
    await _localDataSource.saveNotifications(remoteItems);
  }
}
