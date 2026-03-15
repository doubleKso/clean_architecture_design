import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection_container.dart';
import '../../../../l10n/l10n.dart';
import '../bloc/campaign_list_bloc.dart';
import '../bloc/campaign_list_event.dart';
import '../bloc/campaign_list_state.dart';
import '../widgets/campaign_card.dart';

/// Page for Campaigns.
class CampaignsPage extends StatelessWidget {
  const CampaignsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<CampaignListBloc>()..add(const CampaignListRequested()),
      child: const _CampaignsView(),
    );
  }
}

/// View for Campaigns.
class _CampaignsView extends StatelessWidget {
  const _CampaignsView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: BlocBuilder<CampaignListBloc, CampaignListState>(
        builder: (context, state) {
          if (state.status == CampaignListStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == CampaignListStatus.failure) {
            return Center(
              child: Text(
                state.errorMessage ?? context.l10n.somethingWentWrong,
              ),
            );
          }

          if (state.campaigns.isEmpty) {
            return Center(child: Text(context.l10n.noCampaignsAvailable));
          }

          return ListView.separated(
            itemCount: state.campaigns.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, index) {
              final campaign = state.campaigns[index];

              return CampaignCard(
                campaign: campaign,
                onTap: () {
                  context.go('/campaigns/${campaign.id}', extra: campaign);
                },
              );
            },
          );
        },
      ),
    );
  }
}
