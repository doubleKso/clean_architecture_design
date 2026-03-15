import 'package:app_core/app_core.dart';
import 'package:app_logger/app_logger.dart';

import '../../domain/entities/loyalty_entry.dart';
import '../../domain/repositories/loyalty_repository.dart';
import '../datasources/loyalty_local_data_source.dart';
import '../datasources/loyalty_remote_data_source.dart';

/// Repository implementation for Loyalty.
class LoyaltyRepositoryImpl with LoggerMixin implements LoyaltyRepository {
  LoyaltyRepositoryImpl(
    this._localDataSource,
    this._remoteDataSource, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger(enabled: false);

  final LoyaltyLocalDataSource _localDataSource;
  final LoyaltyRemoteDataSource _remoteDataSource;
  final AppLogger _logger;

  @override
  AppLogger get logger => _logger;

  @override
  LogContext get logContext => const LogContext('LoyaltyRepo');

  @override
  Future<Result<List<LoyaltyEntry>>> getEntries() async {
    try {
      log.debug('Loading loyalty entries from local cache');
      final localItems = await _localDataSource.getEntries();

      try {
        log.debug('Syncing loyalty entries from remote source');
        await _syncFromRemote();
        final syncedItems = await _localDataSource.getEntries();
        log.info(
          'Loaded ${syncedItems.length} loyalty entries from synced cache',
        );
        return Result.success(syncedItems);
      } catch (error) {
        if (localItems.isNotEmpty) {
          log.warning(
            'Remote sync failed, fallback to ${localItems.length} cached loyalty entries',
          );
          return Result.success(localItems);
        }

        log.error(
          'Remote sync failed and no cached loyalty entries',
          error: error,
        );
        return Result.failure(FailureMapper.from(error));
      }
    } catch (error) {
      log.error('Failed to load loyalty entries from cache', error: error);
      return Result.failure(FailureMapper.from(error));
    }
  }

  Future<void> _syncFromRemote() async {
    final remoteItems = await _remoteDataSource.getEntries();
    await _localDataSource.saveEntries(remoteItems);
  }
}
