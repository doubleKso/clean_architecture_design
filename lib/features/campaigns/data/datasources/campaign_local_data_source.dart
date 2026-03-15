import 'package:app_core/app_core.dart';

import '../../../../core/database/app_database.dart';
import '../models/campaign_model.dart';

/// Local data source for Campaign.
abstract class CampaignLocalDataSource {
  Future<List<CampaignModel>> getCampaigns();

  Future<void> saveCampaigns(List<CampaignModel> campaigns);

  Future<void> seedSampleDataIfEmpty();
}

/// Local data source implementation for Campaign.
class CampaignLocalDataSourceImpl implements CampaignLocalDataSource {
  CampaignLocalDataSourceImpl(this._database);

  final AppDatabase _database;

  @override
  Future<List<CampaignModel>> getCampaigns() async {
    try {
      final records = await _database.campaignDao.getAllCampaigns();
      return records.map(CampaignModel.fromRecord).toList(growable: false);
    } catch (error) {
      throw CacheException('Failed to read campaigns from local cache: $error');
    }
  }

  @override
  Future<void> saveCampaigns(List<CampaignModel> campaigns) async {
    try {
      for (final campaign in campaigns) {
        await _database.campaignDao.upsertCampaign(campaign.toCompanion());
      }
    } catch (error) {
      throw CacheException('Failed to save campaigns to local cache: $error');
    }
  }

  @override
  Future<void> seedSampleDataIfEmpty() async {
    try {
      final records = await _database.campaignDao.getAllCampaigns();
      if (records.isNotEmpty) {
        return;
      }

      final now = DateTime.now();
      final samples = <CampaignModel>[
        CampaignModel(
          id: 'cmp-001',
          title: 'Enjoy Your Ramen Campaign',
          description: 'Join this month campaign and collect your rewards.',
          startsAt: DateTime(now.year, now.month, 1),
          endsAt: DateTime(now.year, now.month + 1, 0),
        ),
        CampaignModel(
          id: 'cmp-002',
          title: 'Loyalty Customer Surprise',
          description:
              'Earn loyalty points and exchange for exclusive coupons.',
          startsAt: DateTime(now.year, now.month, 5),
          endsAt: DateTime(now.year, now.month + 1, 5),
        ),
        CampaignModel(
          id: 'cmp-003',
          title: 'Monthly Coupon Festival',
          description: 'Use your digital coupons at participating stores.',
          startsAt: DateTime(now.year, now.month, 10),
          endsAt: DateTime(now.year, now.month + 1, 10),
        ),
      ];

      for (final sample in samples) {
        await _database.campaignDao.upsertCampaign(sample.toCompanion());
      }
    } catch (error) {
      throw CacheException('Failed to seed campaigns in local cache: $error');
    }
  }
}
