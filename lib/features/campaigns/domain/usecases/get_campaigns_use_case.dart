import 'package:app_core/app_core.dart';

import '../entities/campaign.dart';
import '../repositories/campaign_repository.dart';

/// Use case for Get Campaigns.
class GetCampaignsUseCase implements UseCase<List<Campaign>, NoParams> {
  const GetCampaignsUseCase(this._repository);

  final CampaignRepository _repository;

  @override
  Future<Result<List<Campaign>>> call(NoParams params) {
    return _repository.getCampaigns();
  }
}
