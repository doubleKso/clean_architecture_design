import 'package:app_core/app_core.dart';
import 'package:app_logger/app_logger.dart';

import '../../domain/entities/campaign.dart';
import '../../domain/repositories/campaign_repository.dart';
import '../datasources/campaign_local_data_source.dart';
import '../datasources/campaign_remote_data_source.dart';

/// Repository implementation for Campaign.
class CampaignRepositoryImpl with LoggerMixin implements CampaignRepository {
  CampaignRepositoryImpl(
    this._localDataSource,
    this._remoteDataSource, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger(enabled: false);

  final CampaignLocalDataSource _localDataSource;
  final CampaignRemoteDataSource _remoteDataSource;
  final AppLogger _logger;

  @override
  AppLogger get logger => _logger;

  @override
  LogContext get logContext => const LogContext('CampaignRepo');

  @override
  Future<Result<List<Campaign>>> getCampaigns() async {
    try {
      log.debug('Loading campaigns from local cache');
      final localItems = await _localDataSource.getCampaigns();

      try {
        log.debug('Syncing campaigns from remote source');
        await _syncFromRemote();
        final syncedItems = await _localDataSource.getCampaigns();
        log.info('Loaded ${syncedItems.length} campaigns from synced cache');
        return Result.success(syncedItems);
      } catch (error) {
        if (localItems.isNotEmpty) {
          log.warning(
            'Remote sync failed, fallback to ${localItems.length} cached campaigns',
          );
          return Result.success(localItems);
        }

        log.error('Remote sync failed and no cached campaigns', error: error);
        return Result.failure(FailureMapper.from(error));
      }
    } catch (error) {
      log.error('Failed to load campaigns from cache', error: error);
      return Result.failure(FailureMapper.from(error));
    }
  }

  Future<void> _syncFromRemote() async {
    final remoteItems = await _remoteDataSource.getCampaigns();
    await _localDataSource.saveCampaigns(remoteItems);
  }
}
