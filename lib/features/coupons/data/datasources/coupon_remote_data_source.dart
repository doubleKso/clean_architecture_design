import '../../../../app/services/api_service.dart';

import '../models/coupon_model.dart';

/// Remote data source for Coupon.
abstract class CouponRemoteDataSource {
  Future<List<CouponModel>> getCoupons();
}

/// Remote data source implementation for Coupon.
class CouponRemoteDataSourceImpl implements CouponRemoteDataSource {
  CouponRemoteDataSourceImpl(this._apiService);

  final APIService _apiService;

  @override
  Future<List<CouponModel>> getCoupons() async {
    final payload = await _apiService.getList('/coupons');
    return payload.map(CouponModel.fromJson).toList(growable: false);
  }
}
