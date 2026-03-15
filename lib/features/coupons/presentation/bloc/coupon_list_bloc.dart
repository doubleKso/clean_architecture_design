import 'package:app_core/app_core.dart';
import 'package:app_logger/app_logger.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_coupons_use_case.dart';
import 'coupon_list_event.dart';
import 'coupon_list_state.dart';

/// BLoC for Coupon List state and events.
class CouponListBloc extends ResultBloc<CouponListEvent, CouponListState>
    with LoggerMixin {
  CouponListBloc(this._getCouponsUseCase, {AppLogger? logger})
    : _logger = logger ?? AppLogger(enabled: false),
      super(const CouponListState()) {
    on<CouponListRequested>(_onCouponListRequested);
  }

  final GetCouponsUseCase _getCouponsUseCase;
  final AppLogger _logger;

  @override
  AppLogger get logger => _logger;

  @override
  LogContext get logContext => const LogContext('CouponBloc');

  Future<void> _onCouponListRequested(
    CouponListRequested event,
    Emitter<CouponListState> emit,
  ) async {
    log.info('Coupon list requested');
    await executeResult(
      emit: emit,
      loadingState: state.copyWith(status: CouponListStatus.loading),
      request: () => _getCouponsUseCase(const NoParams()),
      onFailure: (failure) {
        log.warning('Failed to load coupon list: ${failure.message}');
        return state.copyWith(
          status: CouponListStatus.failure,
          errorMessage: failure.message,
        );
      },
      onSuccess: (coupons) {
        log.info('Coupon list loaded (${coupons.length} items)');
        return state.copyWith(
          status: CouponListStatus.success,
          coupons: coupons,
        );
      },
    );
  }
}
