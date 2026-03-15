import 'package:flutter/material.dart';

import '../../../../l10n/formatters.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/coupon.dart';

/// Represents Coupon Card.
class CouponCard extends StatelessWidget {
  const CouponCard({required this.coupon, required this.onTap, super.key});

  final Coupon coupon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formattedAmount = formatNumber(context, coupon.amount);
    final formattedQuantity = formatNumber(context, coupon.quantity);
    final formattedExpiry = formatDateShort(context, coupon.expiresAt);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(coupon.code, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(coupon.campaignTitle, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(context.l10n.amountValue(formattedAmount)),
              Text(context.l10n.qtyValue(formattedQuantity)),
              Text(context.l10n.expiresValue(formattedExpiry)),
              const SizedBox(height: 8),
              Chip(
                label: Text(
                  coupon.isRedeemed
                      ? context.l10n.redeemed
                      : context.l10n.available,
                ),
                avatar: Icon(
                  coupon.isRedeemed ? Icons.check_circle : Icons.local_offer,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
