import 'package:app_core/app_core.dart';

import '../entities/loyalty_entry.dart';

/// Repository for Loyalty.
abstract class LoyaltyRepository {
  Future<Result<List<LoyaltyEntry>>> getEntries();
}
