import 'package:equatable/equatable.dart';

import '../../domain/entities/campaign.dart';

/// Supported Campaign List Status values.
enum CampaignListStatus { initial, loading, success, failure }

/// State for Campaign List.
class CampaignListState extends Equatable {
  const CampaignListState({
    this.status = CampaignListStatus.initial,
    this.campaigns = const <Campaign>[],
    this.errorMessage,
  });

  final CampaignListStatus status;
  final List<Campaign> campaigns;
  final String? errorMessage;

  CampaignListState copyWith({
    CampaignListStatus? status,
    List<Campaign>? campaigns,
    String? errorMessage,
  }) {
    return CampaignListState(
      status: status ?? this.status,
      campaigns: campaigns ?? this.campaigns,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, campaigns, errorMessage];
}
