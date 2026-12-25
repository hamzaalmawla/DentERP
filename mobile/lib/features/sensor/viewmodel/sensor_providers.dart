import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../auth/session/model/auth_session.dart';
import '../../auth/session/viewmodel/auth_session_controller.dart';
import '../model/sensor_guard.dart';
import '../model/sensor_repository.dart';
import '../model/sensor_store.dart';

/// Whether this app can reach a clinic's sensor bridge: on Android only. A browser cannot
/// search the clinic's Wi-Fi, so iPhone users upload the X-ray as a photo.
final sensorSupportedProvider = Provider<bool>(
  (ref) => !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
);

/// The app's [SensorRepository]. Tests override it with a fake.
final sensorRepositoryProvider = Provider<SensorRepository>((ref) {
  final repository = BridgeSensorRepository(
    api: ref.watch(apiClientProvider),
    store: SecureSensorStore(),
    userId: ref.watch(loggedInUserProvider),
  );
  ref.onDispose(repository.dispose);
  return repository;
});

/// Keeps BR-16 for the app's whole life; SpuDentalApp watches it.
final sensorGuardProvider = Provider<void>((ref) {
  if (!ref.watch(sensorSupportedProvider)) return;
  final guard = SensorGuard(ref.watch(sensorRepositoryProvider));
  bool loggedIn() => ref.read(authSessionProvider) is AuthLoggedIn;
  ref.listen(authSessionProvider, (previous, next) {
    if (next is AuthLoggedIn && previous is! AuthLoggedIn) guard.start();
    if (next is AuthLoggedOut && previous is! AuthLoggedOut) guard.end();
  }, fireImmediately: true);
  final lifecycle = AppLifecycleListener(
    onHide: guard.pause,
    onShow: () {
      if (loggedIn()) guard.start();
    },
  );
  ref.onDispose(() {
    lifecycle.dispose();
    guard.pause();
  });
});
