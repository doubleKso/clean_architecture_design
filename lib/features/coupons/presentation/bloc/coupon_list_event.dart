import 'package:equatable/equatable.dart';

/// Event for Coupon List.
sealed class CouponListEvent extends Equatable {
  const CouponListEvent();

  @override
  List<Object?> get props => [];
}

/// Represents Coupon List Requested.
final class CouponListRequested extends CouponListEvent {
  const CouponListRequested();
}
