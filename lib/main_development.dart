import 'app/app.dart';

/// Executes main.
Future<void> main() async {
  await bootstrap(
    () => const OfflinePOSApp(),
    environmentOverride: AppEnvironment.development,
  );
}
