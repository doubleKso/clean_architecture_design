import '../../../../app/services/api_service.dart';

import '../models/loyalty_entry_model.dart';

/// Remote data source for Loyalty.
abstract class LoyaltyRemoteDataSource {
  Future<List<LoyaltyEntryModel>> getEntries();
}

/// Remote data source implementation for Loyalty.
class LoyaltyRemoteDataSourceImpl implements LoyaltyRemoteDataSource {
  LoyaltyRemoteDataSourceImpl(this._apiService);

  final APIService _apiService;

  @override
  Future<List<LoyaltyEntryModel>> getEntries() async {
    final payload = await _apiService.getList('/loyalty/entries');
    return payload.map(LoyaltyEntryModel.fromJson).toList(growable: false);
  }
}
