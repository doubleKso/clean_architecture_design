import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection_container.dart';
import '../../../../l10n/l10n.dart';
import '../bloc/coupon_list_bloc.dart';
import '../bloc/coupon_list_event.dart';
import '../bloc/coupon_list_state.dart';
import '../widgets/coupon_card.dart';

/// Page for Coupons.
class CouponsPage extends StatelessWidget {
  const CouponsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CouponListBloc>()..add(const CouponListRequested()),
      child: const _CouponsView(),
    );
  }
}

/// View for Coupons.
class _CouponsView extends StatelessWidget {
  const _CouponsView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: BlocBuilder<CouponListBloc, CouponListState>(
        builder: (context, state) {
          if (state.status == CouponListStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == CouponListStatus.failure) {
            return Center(
              child: Text(
                state.errorMessage ?? context.l10n.somethingWentWrong,
              ),
            );
          }

          if (state.coupons.isEmpty) {
            return Center(child: Text(context.l10n.noCouponsAvailable));
          }

          return ListView.separated(
            itemCount: state.coupons.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, index) {
              final coupon = state.coupons[index];

              return CouponCard(
                coupon: coupon,
                onTap: () {
                  context.go('/coupons/${coupon.id}', extra: coupon);
                },
              );
            },
          );
        },
      ),
    );
  }
}
