import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_path.dart';
import '../../../../l10n/formatters.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/coupon.dart';

/// Page for Coupon Detail.
class CouponDetailPage extends StatelessWidget {
  const CouponDetailPage({required this.coupon, super.key});

  final Coupon coupon;

  @override
  Widget build(BuildContext context) {
    final isRedeemed = coupon.isRedeemed;
    final formattedAmount = formatNumber(context, coupon.amount);
    final formattedQuantity = formatNumber(context, coupon.quantity);
    final formattedExpiry = formatDateShort(context, coupon.expiresAt);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(coupon.code, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coupon.campaignTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(context.l10n.amountValue(formattedAmount)),
                  Text(context.l10n.quantityValue(formattedQuantity)),
                  Text(context.l10n.expiresValue(formattedExpiry)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: isRedeemed
                ? null
                : () {
                    context.push(
                      '${RouterPath.I.rewardClaim.fullPath}/${coupon.id}',
                      extra: coupon,
                    );
                  },
            icon: Icon(isRedeemed ? Icons.check : Icons.redeem),
            label: Text(
              isRedeemed
                  ? context.l10n.alreadyRedeemed
                  : context.l10n.redeemCoupon,
            ),
          ),
        ],
      ),
    );
  }
}
