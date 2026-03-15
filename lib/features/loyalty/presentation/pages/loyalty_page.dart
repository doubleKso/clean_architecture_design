import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection_container.dart';
import '../../../../l10n/formatters.dart';
import '../../../../l10n/l10n.dart';
import '../bloc/loyalty_list_bloc.dart';
import '../bloc/loyalty_list_event.dart';
import '../bloc/loyalty_list_state.dart';
import '../widgets/loyalty_entry_card.dart';

/// Page for Loyalty.
class LoyaltyPage extends StatelessWidget {
  const LoyaltyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<LoyaltyListBloc>()..add(const LoyaltyListRequested()),
      child: const _LoyaltyView(),
    );
  }
}

/// View for Loyalty.
class _LoyaltyView extends StatelessWidget {
  const _LoyaltyView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: BlocBuilder<LoyaltyListBloc, LoyaltyListState>(
        builder: (context, state) {
          if (state.status == LoyaltyListStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == LoyaltyListStatus.failure) {
            return Center(
              child: Text(
                state.errorMessage ?? context.l10n.somethingWentWrong,
              ),
            );
          }

          if (state.entries.isEmpty) {
            return Center(child: Text(context.l10n.noLoyaltyHistoryFound));
          }

          return Column(
            children: [
              Card(
                child: ListTile(
                  title: Text(context.l10n.totalPoints),
                  trailing: Text(
                    formatNumber(context, state.totalPoints),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: state.entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, index) {
                    return LoyaltyEntryCard(entry: state.entries[index]);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
