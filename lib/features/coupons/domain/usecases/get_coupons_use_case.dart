import 'package:app_core/app_core.dart';

import '../entities/coupon.dart';
import '../repositories/coupon_repository.dart';

/// Use case for Get Coupons.
class GetCouponsUseCase implements UseCase<List<Coupon>, NoParams> {
  const GetCouponsUseCase(this._repository);

  final CouponRepository _repository;

  @override
  Future<Result<List<Coupon>>> call(NoParams params) {
    return _repository.getCoupons();
  }
}
