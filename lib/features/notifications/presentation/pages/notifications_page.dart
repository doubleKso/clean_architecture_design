import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection_container.dart';
import '../../../../l10n/l10n.dart';
import '../bloc/notification_list_bloc.dart';
import '../bloc/notification_list_event.dart';
import '../bloc/notification_list_state.dart';
import '../widgets/notification_card.dart';

/// Page for Notifications.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<NotificationListBloc>()..add(const NotificationListRequested()),
      child: const _NotificationsView(),
    );
  }
}

/// View for Notifications.
class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: BlocBuilder<NotificationListBloc, NotificationListState>(
        builder: (context, state) {
          if (state.status == NotificationListStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == NotificationListStatus.failure) {
            return Center(
              child: Text(
                state.errorMessage ?? context.l10n.somethingWentWrong,
              ),
            );
          }

          if (state.notifications.isEmpty) {
            return Center(child: Text(context.l10n.noNotificationsAvailable));
          }

          return ListView.separated(
            itemCount: state.notifications.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, index) {
              final notification = state.notifications[index];

              return NotificationCard(
                notification: notification,
                onTap: () {
                  context.read<NotificationListBloc>().add(
                    NotificationMarkedAsRead(notification.id),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
