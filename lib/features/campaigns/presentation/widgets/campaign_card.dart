import 'package:flutter/material.dart';

import '../../../../l10n/formatters.dart';
import '../../domain/entities/campaign.dart';

/// Represents Campaign Card.
class CampaignCard extends StatelessWidget {
  const CampaignCard({required this.campaign, required this.onTap, super.key});

  final Campaign campaign;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(campaign.title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(campaign.description, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              Text(
                formatDateRangeShort(
                  context,
                  campaign.startsAt,
                  campaign.endsAt,
                ),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
