import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/api/api_providers.dart';
import 'features/auth/session/viewmodel/auth_providers.dart';

void main() {
  runApp(
    ProviderScope(
      // The API client keeps its tokens in the auth feature's secure storage.
      overrides: [tokenStoreProvider.overrideWith((ref) => ref.watch(secureSessionStoreProvider))],
      child: const SpuDentalApp(),
    ),
  );
}
