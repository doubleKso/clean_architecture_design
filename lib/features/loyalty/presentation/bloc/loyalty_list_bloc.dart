import 'package:app_core/app_core.dart';
import 'package:app_logger/app_logger.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_loyalty_entries_use_case.dart';
import 'loyalty_list_event.dart';
import 'loyalty_list_state.dart';

/// BLoC for Loyalty List state and events.
class LoyaltyListBloc extends ResultBloc<LoyaltyListEvent, LoyaltyListState>
    with LoggerMixin {
  LoyaltyListBloc(this._getLoyaltyEntriesUseCase, {AppLogger? logger})
    : _logger = logger ?? AppLogger(enabled: false),
      super(const LoyaltyListState()) {
    on<LoyaltyListRequested>(_onLoyaltyListRequested);
  }

  final GetLoyaltyEntriesUseCase _getLoyaltyEntriesUseCase;
  final AppLogger _logger;

  @override
  AppLogger get logger => _logger;

  @override
  LogContext get logContext => const LogContext('LoyaltyBloc');

  Future<void> _onLoyaltyListRequested(
    LoyaltyListRequested event,
    Emitter<LoyaltyListState> emit,
  ) async {
    log.info('Loyalty list requested');
    await executeResult(
      emit: emit,
      loadingState: state.copyWith(status: LoyaltyListStatus.loading),
      request: () => _getLoyaltyEntriesUseCase(const NoParams()),
      onFailure: (failure) {
        log.warning('Failed to load loyalty list: ${failure.message}');
        return state.copyWith(
          status: LoyaltyListStatus.failure,
          errorMessage: failure.message,
        );
      },
      onSuccess: (entries) {
        log.info('Loyalty list loaded (${entries.length} items)');
        return state.copyWith(
          status: LoyaltyListStatus.success,
          entries: entries,
        );
      },
    );
  }
}
