import '../../../../app/services/api_service.dart';

import '../models/campaign_model.dart';

/// Remote data source for Campaign.
abstract class CampaignRemoteDataSource {
  Future<List<CampaignModel>> getCampaigns();
}

/// Remote data source implementation for Campaign.
class CampaignRemoteDataSourceImpl implements CampaignRemoteDataSource {
  CampaignRemoteDataSourceImpl(this._apiService);

  final APIService _apiService;

  @override
  Future<List<CampaignModel>> getCampaigns() async {
    final payload = await _apiService.getList('/campaigns');
    return payload.map(CampaignModel.fromJson).toList(growable: false);
  }
}
