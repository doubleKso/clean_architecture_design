import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/coupon.dart';

/// Data model for Coupon.
class CouponModel extends Coupon {
  const CouponModel({
    required super.id,
    required super.code,
    required super.campaignTitle,
    required super.amount,
    required super.quantity,
    required super.expiresAt,
    required super.isRedeemed,
  });

  factory CouponModel.fromRecord(CouponRecord record) {
    return CouponModel(
      id: record.id,
      code: record.code,
      campaignTitle: record.campaignTitle,
      amount: record.amount,
      quantity: record.quantity,
      expiresAt: record.expiresAt,
      isRedeemed: record.isRedeemed,
    );
  }

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      id: _asString(json['id']),
      code: _asString(json['code']),
      campaignTitle: _asString(json['campaignTitle']),
      amount: _asInt(json['amount']),
      quantity: _asInt(json['quantity']),
      expiresAt: _asDateTime(json['expiresAt']),
      isRedeemed: _asBool(json['isRedeemed']),
    );
  }

  CouponRecordsCompanion toCompanion() {
    return CouponRecordsCompanion.insert(
      id: id,
      code: code,
      campaignTitle: campaignTitle,
      amount: amount,
      quantity: quantity,
      expiresAt: expiresAt,
      isRedeemed: Value(isRedeemed),
    );
  }

  static String _asString(dynamic value) {
    return value?.toString() ?? '';
  }

  static int _asInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _asBool(dynamic value) {
    if (value is bool) {
      return value;
    }

    return value?.toString().toLowerCase() == 'true';
  }

  static DateTime _asDateTime(dynamic value) {
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }

    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }

    return DateTime.now();
  }
}
