import 'package:equatable/equatable.dart';

/// Represents Coupon.
class Coupon extends Equatable {
  const Coupon({
    required this.id,
    required this.code,
    required this.campaignTitle,
    required this.amount,
    required this.quantity,
    required this.expiresAt,
    required this.isRedeemed,
  });

  final String id;
  final String code;
  final String campaignTitle;
  final int amount;
  final int quantity;
  final DateTime expiresAt;
  final bool isRedeemed;

  @override
  List<Object?> get props => [
    id,
    code,
    campaignTitle,
    amount,
    quantity,
    expiresAt,
    isRedeemed,
  ];
}
