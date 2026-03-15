import 'package:flutter/material.dart';

import '../../../../l10n/formatters.dart';
import '../../domain/entities/loyalty_entry.dart';

/// Represents Loyalty Entry Card.
class LoyaltyEntryCard extends StatelessWidget {
  const LoyaltyEntryCard({required this.entry, super.key});

  final LoyaltyEntry entry;

  @override
  Widget build(BuildContext context) {
    final isPositive = entry.points >= 0;
    final pointsValue = formatNumber(context, entry.points.abs());
    final sign = isPositive ? '+' : '';

    return Card(
      child: ListTile(
        title: Text(entry.title),
        subtitle: Text(formatDateShort(context, entry.createdAt)),
        trailing: Text(
          '$sign$pointsValue',
          style: TextStyle(
            color: isPositive ? Colors.green : Colors.red,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
