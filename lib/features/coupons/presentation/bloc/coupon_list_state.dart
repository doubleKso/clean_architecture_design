import 'package:equatable/equatable.dart';

import '../../domain/entities/coupon.dart';

/// Supported Coupon List Status values.
enum CouponListStatus { initial, loading, success, failure }

/// State for Coupon List.
class CouponListState extends Equatable {
  const CouponListState({
    this.status = CouponListStatus.initial,
    this.coupons = const <Coupon>[],
    this.errorMessage,
  });

  final CouponListStatus status;
  final List<Coupon> coupons;
  final String? errorMessage;

  CouponListState copyWith({
    CouponListStatus? status,
    List<Coupon>? coupons,
    String? errorMessage,
  }) {
    return CouponListState(
      status: status ?? this.status,
      coupons: coupons ?? this.coupons,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, coupons, errorMessage];
}
