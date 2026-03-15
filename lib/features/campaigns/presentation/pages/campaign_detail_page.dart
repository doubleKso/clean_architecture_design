import 'package:flutter/material.dart';

import '../../../../l10n/formatters.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/campaign.dart';

/// Page for Campaign Detail.
class CampaignDetailPage extends StatelessWidget {
  const CampaignDetailPage({required this.campaign, super.key});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            campaign.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.descriptionLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(campaign.description),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month),
              title: Text(context.l10n.campaignPeriodLabel),
              subtitle: Text(
                formatDateRangeShort(
                  context,
                  campaign.startsAt,
                  campaign.endsAt,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
