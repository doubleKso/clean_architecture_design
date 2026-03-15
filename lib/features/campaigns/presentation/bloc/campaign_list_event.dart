import 'package:equatable/equatable.dart';

/// Event for Campaign List.
sealed class CampaignListEvent extends Equatable {
  const CampaignListEvent();

  @override
  List<Object?> get props => [];
}

/// Represents Campaign List Requested.
final class CampaignListRequested extends CampaignListEvent {
  const CampaignListRequested();
}
