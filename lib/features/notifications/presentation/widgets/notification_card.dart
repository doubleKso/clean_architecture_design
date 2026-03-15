import 'package:flutter/material.dart';

import '../../domain/entities/user_notification.dart';

/// Represents Notification Card.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    required this.notification,
    required this.onTap,
    super.key,
  });

  final UserNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(notification.title),
        subtitle: Text(notification.body),
        trailing: notification.isRead
            ? const Icon(Icons.done, color: Colors.grey)
            : const Icon(Icons.fiber_new, color: Colors.red),
      ),
    );
  }
}
