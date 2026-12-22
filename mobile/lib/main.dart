import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/api/api_providers.dart';
import 'core/startup/push_startup.dart';
import 'features/auth/session/viewmodel/auth_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase starts only in push builds; when it fails the app still starts, with push off.
  await startPush(enabled: pushEnabled);
  runApp(
    ProviderScope(
      overrides: [
        // The API client keeps its tokens in the auth feature's secure storage.
        tokenStoreProvider.overrideWith((ref) => ref.watch(secureSessionStoreProvider)),
        // The login and logout look after the work these features keep on the phone.
        localWorkOverride,
      ],
      child: const SpuDentalApp(),
    ),
  );
}
