import 'package:app_core/app_core.dart';
import 'package:app_logger/app_logger.dart';

import '../../domain/entities/coupon.dart';
import '../../domain/repositories/coupon_repository.dart';
import '../datasources/coupon_local_data_source.dart';
import '../datasources/coupon_remote_data_source.dart';

/// Repository implementation for Coupon.
class CouponRepositoryImpl with LoggerMixin implements CouponRepository {
  CouponRepositoryImpl(
    this._localDataSource,
    this._remoteDataSource, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger(enabled: false);

  final CouponLocalDataSource _localDataSource;
  final CouponRemoteDataSource _remoteDataSource;
  final AppLogger _logger;

  @override
  AppLogger get logger => _logger;

  @override
  LogContext get logContext => const LogContext('CouponRepo');

  @override
  Future<Result<List<Coupon>>> getCoupons() async {
    try {
      log.debug('Loading coupons from local cache');
      final localItems = await _localDataSource.getCoupons();

      try {
        log.debug('Syncing coupons from remote source');
        await _syncFromRemote();
        final syncedItems = await _localDataSource.getCoupons();
        log.info('Loaded ${syncedItems.length} coupons from synced cache');
        return Result.success(syncedItems);
      } catch (error) {
        if (localItems.isNotEmpty) {
          log.warning(
            'Remote sync failed, fallback to ${localItems.length} cached coupons',
          );
          return Result.success(localItems);
        }

        log.error('Remote sync failed and no cached coupons', error: error);
        return Result.failure(FailureMapper.from(error));
      }
    } catch (error) {
      log.error('Failed to load coupons from cache', error: error);
      return Result.failure(FailureMapper.from(error));
    }
  }

  Future<void> _syncFromRemote() async {
    final remoteItems = await _remoteDataSource.getCoupons();
    await _localDataSource.saveCoupons(remoteItems);
  }
}
