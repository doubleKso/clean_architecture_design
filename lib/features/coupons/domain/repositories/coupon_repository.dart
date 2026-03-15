import 'package:app_core/app_core.dart';

import '../entities/coupon.dart';

/// Repository for Coupon.
abstract class CouponRepository {
  Future<Result<List<Coupon>>> getCoupons();
}
