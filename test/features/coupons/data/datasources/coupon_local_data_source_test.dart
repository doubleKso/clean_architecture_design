import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexxus_app/core/core.dart';
import 'package:nexxus_app/features/coupons/feature_coupons.dart';

void main() {
  late AppDatabase database;
  late CouponLocalDataSource dataSource;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = CouponLocalDataSourceImpl(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('seedSampleDataIfEmpty inserts initial coupons', () async {
    await dataSource.seedSampleDataIfEmpty();

    final coupons = await dataSource.getCoupons();

    expect(coupons.length, equals(3));
    expect(coupons.first.code.isNotEmpty, isTrue);
  });

  test('seedSampleDataIfEmpty is idempotent', () async {
    await dataSource.seedSampleDataIfEmpty();
    await dataSource.seedSampleDataIfEmpty();

    final coupons = await dataSource.getCoupons();

    expect(coupons.length, equals(3));
  });
}
