import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexxus_app/core/core.dart';
import 'package:nexxus_app/features/notifications/feature_notifications.dart';

void main() {
  late AppDatabase database;
  late NotificationLocalDataSource dataSource;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = NotificationLocalDataSourceImpl(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('markAsRead updates notification read state', () async {
    await dataSource.seedSampleDataIfEmpty();

    final notificationsBefore = await dataSource.getNotifications();
    final unread = notificationsBefore.firstWhere((item) => !item.isRead);

    await dataSource.markAsRead(unread.id);

    final notificationsAfter = await dataSource.getNotifications();
    final updated = notificationsAfter.firstWhere(
      (item) => item.id == unread.id,
    );

    expect(updated.isRead, isTrue);
  });
}
