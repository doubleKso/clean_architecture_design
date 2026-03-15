import 'package:app_core/app_core.dart';
import 'package:app_logger/app_logger.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_campaigns_use_case.dart';
import 'campaign_list_event.dart';
import 'campaign_list_state.dart';

/// BLoC for Campaign List state and events.
class CampaignListBloc extends ResultBloc<CampaignListEvent, CampaignListState>
    with LoggerMixin {
  CampaignListBloc(this._getCampaignsUseCase, {AppLogger? logger})
    : _logger = logger ?? AppLogger(enabled: false),
      super(const CampaignListState()) {
    on<CampaignListRequested>(_onCampaignListRequested);
  }

  final GetCampaignsUseCase _getCampaignsUseCase;
  final AppLogger _logger;

  @override
  AppLogger get logger => _logger;

  @override
  LogContext get logContext => const LogContext('CampaignBloc');

  Future<void> _onCampaignListRequested(
    CampaignListRequested event,
    Emitter<CampaignListState> emit,
  ) async {
    log.info('Campaign list requested');
    await executeResult(
      emit: emit,
      loadingState: state.copyWith(status: CampaignListStatus.loading),
      request: () => _getCampaignsUseCase(const NoParams()),
      onFailure: (failure) {
        log.warning('Failed to load campaign list: ${failure.message}');
        return state.copyWith(
          status: CampaignListStatus.failure,
          errorMessage: failure.message,
        );
      },
      onSuccess: (campaigns) {
        log.info('Campaign list loaded (${campaigns.length} items)');
        return state.copyWith(
          status: CampaignListStatus.success,
          campaigns: campaigns,
        );
      },
    );
  }
}
