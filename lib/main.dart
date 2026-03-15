import 'package:flutter/foundation.dart';

import 'app/app.dart';

/// Executes main.
Future<void> main() async {
  await bootstrap(
    () => const OfflinePOSApp(),
    environmentOverride: kReleaseMode
        ? AppEnvironment.production
        : AppEnvironment.development,
  );
}
