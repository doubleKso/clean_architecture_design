import '../../../../core/database/app_database.dart';
import '../../domain/entities/campaign.dart';

/// Data model for Campaign.
class CampaignModel extends Campaign {
  const CampaignModel({
    required super.id,
    required super.title,
    required super.description,
    required super.startsAt,
    required super.endsAt,
  });

  factory CampaignModel.fromRecord(CampaignRecord record) {
    return CampaignModel(
      id: record.id,
      title: record.title,
      description: record.description,
      startsAt: record.startsAt,
      endsAt: record.endsAt,
    );
  }

  factory CampaignModel.fromJson(Map<String, dynamic> json) {
    return CampaignModel(
      id: _asString(json['id']),
      title: _asString(json['title']),
      description: _asString(json['description']),
      startsAt: _asDateTime(json['startsAt']),
      endsAt: _asDateTime(json['endsAt']),
    );
  }

  CampaignRecordsCompanion toCompanion() {
    return CampaignRecordsCompanion.insert(
      id: id,
      title: title,
      description: description,
      startsAt: startsAt,
      endsAt: endsAt,
    );
  }

  static String _asString(dynamic value) {
    return value?.toString() ?? '';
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
