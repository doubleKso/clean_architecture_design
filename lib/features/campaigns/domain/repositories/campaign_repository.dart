import 'package:app_core/app_core.dart';

import '../entities/campaign.dart';

/// Repository for Campaign.
abstract class CampaignRepository {
  Future<Result<List<Campaign>>> getCampaigns();
}
