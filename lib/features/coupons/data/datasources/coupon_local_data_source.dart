import 'package:app_core/app_core.dart';

import '../../../../core/database/app_database.dart';
import '../models/coupon_model.dart';

/// Local data source for Coupon.
abstract class CouponLocalDataSource {
  Future<List<CouponModel>> getCoupons();

  Future<void> saveCoupons(List<CouponModel> coupons);

  Future<void> seedSampleDataIfEmpty();
}

/// Local data source implementation for Coupon.
class CouponLocalDataSourceImpl implements CouponLocalDataSource {
  CouponLocalDataSourceImpl(this._database);

  final AppDatabase _database;

  @override
  Future<List<CouponModel>> getCoupons() async {
    try {
      final records = await _database.couponDao.getAllCoupons();
      return records.map(CouponModel.fromRecord).toList(growable: false);
    } catch (error) {
      throw CacheException('Failed to read coupons from local cache: $error');
    }
  }

  @override
  Future<void> saveCoupons(List<CouponModel> coupons) async {
    try {
      for (final coupon in coupons) {
        await _database.couponDao.upsertCoupon(coupon.toCompanion());
      }
    } catch (error) {
      throw CacheException('Failed to save coupons to local cache: $error');
    }
  }

  @override
  Future<void> seedSampleDataIfEmpty() async {
    try {
      final records = await _database.couponDao.getAllCoupons();
      if (records.isNotEmpty) {
        return;
      }

      final now = DateTime.now();
      final samples = <CouponModel>[
        CouponModel(
          id: 'cpn-001',
          code: 'LBE000000000001',
          campaignTitle: 'Enjoy Your Ramen Campaign',
          amount: 3000,
          quantity: 1,
          expiresAt: DateTime(now.year, now.month + 1, 1),
          isRedeemed: false,
        ),
        CouponModel(
          id: 'cpn-002',
          code: 'CCC228PJ4E2F4EMY07',
          campaignTitle: 'Loyalty Customer Surprise',
          amount: 5000,
          quantity: 1,
          expiresAt: DateTime(now.year, now.month + 1, 3),
          isRedeemed: false,
        ),
        CouponModel(
          id: 'cpn-003',
          code: 'ABC228PJ4E2F4EMZ19',
          campaignTitle: 'Monthly Coupon Festival',
          amount: 7000,
          quantity: 2,
          expiresAt: DateTime(now.year, now.month + 1, 6),
          isRedeemed: true,
        ),
      ];

      for (final sample in samples) {
        await _database.couponDao.upsertCoupon(sample.toCompanion());
      }
    } catch (error) {
      throw CacheException('Failed to seed coupons in local cache: $error');
    }
  }
}
