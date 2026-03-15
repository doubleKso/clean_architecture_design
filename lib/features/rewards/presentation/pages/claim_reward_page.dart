import 'package:flutter/material.dart';

import '../../../../l10n/formatters.dart';
import '../../../../l10n/l10n.dart';
import '../../../coupons/domain/entities/coupon.dart';

/// Page for Claim Reward.
class ClaimRewardPage extends StatelessWidget {
  const ClaimRewardPage({required this.couponId, super.key, this.coupon});

  final String couponId;
  final Coupon? coupon;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = coupon?.campaignTitle ?? l10n.couponReward;
    final code = coupon?.code ?? couponId;
    final isRedeemed = coupon?.isRedeemed ?? false;
    final formattedAmount = coupon == null
        ? null
        : formatNumber(context, coupon!.amount);
    final formattedQuantity = coupon == null
        ? null
        : formatNumber(context, coupon!.quantity);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.claimRewardTitle)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.couponIdValue(couponId)),
                    const SizedBox(height: 4),
                    Text(l10n.codeValue(code)),
                    if (coupon != null) ...[
                      const SizedBox(height: 4),
                      Text(l10n.amountValue(formattedAmount!)),
                      Text(l10n.quantityValue(formattedQuantity!)),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: isRedeemed
                  ? null
                  : () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.rewardClaimSubmittedDemo)),
                      );
                    },
              icon: Icon(isRedeemed ? Icons.check : Icons.card_giftcard),
              label: Text(isRedeemed ? l10n.alreadyClaimed : l10n.confirmClaim),
            ),
          ],
        ),
      ),
    );
  }
}
