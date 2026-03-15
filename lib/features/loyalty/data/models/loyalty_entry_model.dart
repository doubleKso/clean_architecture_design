import '../../../../core/database/app_database.dart';
import '../../domain/entities/loyalty_entry.dart';

/// Data model for Loyalty Entry.
class LoyaltyEntryModel extends LoyaltyEntry {
  const LoyaltyEntryModel({
    required super.id,
    required super.title,
    required super.points,
    required super.createdAt,
  });

  factory LoyaltyEntryModel.fromRecord(LoyaltyRecord record) {
    return LoyaltyEntryModel(
      id: record.id,
      title: record.title,
      points: record.points,
      createdAt: record.createdAt,
    );
  }

  factory LoyaltyEntryModel.fromJson(Map<String, dynamic> json) {
    return LoyaltyEntryModel(
      id: _asString(json['id']),
      title: _asString(json['title']),
      points: _asInt(json['points']),
      createdAt: _asDateTime(json['createdAt']),
    );
  }

  LoyaltyRecordsCompanion toCompanion() {
    return LoyaltyRecordsCompanion.insert(
      id: id,
      title: title,
      points: points,
      createdAt: createdAt,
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
