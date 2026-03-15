import 'package:app_core/app_core.dart';

import '../../../../core/database/app_database.dart';
import '../models/loyalty_entry_model.dart';

/// Local data source for Loyalty.
abstract class LoyaltyLocalDataSource {
  Future<List<LoyaltyEntryModel>> getEntries();

  Future<void> saveEntries(List<LoyaltyEntryModel> entries);

  Future<void> seedSampleDataIfEmpty();
}

/// Local data source implementation for Loyalty.
class LoyaltyLocalDataSourceImpl implements LoyaltyLocalDataSource {
  LoyaltyLocalDataSourceImpl(this._database);

  final AppDatabase _database;

  @override
  Future<List<LoyaltyEntryModel>> getEntries() async {
    try {
      final records = await _database.loyaltyDao.getAllEntries();
      return records.map(LoyaltyEntryModel.fromRecord).toList(growable: false);
    } catch (error) {
      throw CacheException(
        'Failed to read loyalty entries from local cache: $error',
      );
    }
  }

  @override
  Future<void> saveEntries(List<LoyaltyEntryModel> entries) async {
    try {
      for (final entry in entries) {
        await _database.loyaltyDao.upsertEntry(entry.toCompanion());
      }
    } catch (error) {
      throw CacheException(
        'Failed to save loyalty entries to local cache: $error',
      );
    }
  }

  @override
  Future<void> seedSampleDataIfEmpty() async {
    try {
      final records = await _database.loyaltyDao.getAllEntries();
      if (records.isNotEmpty) {
        return;
      }

      final now = DateTime.now();
      final samples = <LoyaltyEntryModel>[
        LoyaltyEntryModel(
          id: 'lty-001',
          title: 'Welcome bonus',
          points: 100,
          createdAt: now.subtract(const Duration(days: 10)),
        ),
        LoyaltyEntryModel(
          id: 'lty-002',
          title: 'Campaign purchase reward',
          points: 250,
          createdAt: now.subtract(const Duration(days: 4)),
        ),
        LoyaltyEntryModel(
          id: 'lty-003',
          title: 'Coupon redemption',
          points: -80,
          createdAt: now.subtract(const Duration(days: 1)),
        ),
      ];

      for (final sample in samples) {
        await _database.loyaltyDao.upsertEntry(sample.toCompanion());
      }
    } catch (error) {
      throw CacheException(
        'Failed to seed loyalty entries in local cache: $error',
      );
    }
  }
}
