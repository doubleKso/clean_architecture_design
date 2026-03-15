import 'package:app_core/app_core.dart';

import '../entities/loyalty_entry.dart';
import '../repositories/loyalty_repository.dart';

/// Use case for Get Loyalty Entries.
class GetLoyaltyEntriesUseCase
    implements UseCase<List<LoyaltyEntry>, NoParams> {
  const GetLoyaltyEntriesUseCase(this._repository);

  final LoyaltyRepository _repository;

  @override
  Future<Result<List<LoyaltyEntry>>> call(NoParams params) {
    return _repository.getEntries();
  }
}
