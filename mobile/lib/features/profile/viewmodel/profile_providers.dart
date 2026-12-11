import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../shared/models/auth.dart';
import '../../auth/session/model/auth_session.dart';
import '../../auth/session/viewmodel/auth_session_controller.dart';
import '../model/device_registration.dart';
import '../model/profile_repository.dart';
import '../model/push_token_source.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(apiClientProvider)),
);

/// Push is on only in builds made with `--dart-define=PUSH_ENABLED=true`, which need the
/// Firebase project files (to be confirmed). Tests override this with a fake.
final pushTokenSourceProvider = Provider<PushTokenSource>(
  (ref) => const bool.fromEnvironment('PUSH_ENABLED')
      ? const FirebasePushTokenSource()
      : const DisabledPushTokenSource(),
);

/// The logged-in user's profile from `GET me/`.
final myProfileProvider = FutureProvider.autoDispose<Profile>(
  (ref) => ref.watch(profileRepositoryProvider).load(),
);

/// Keeps the push token registered. SpuDentalApp watches it for the app's whole life; it
/// follows the login state, the API language and the push service's new tokens.
final deviceRegistrationProvider = Provider<DeviceRegistration>((ref) {
  final source = ref.watch(pushTokenSourceProvider);
  final registration = DeviceRegistration(
    repository: ref.watch(profileRepositoryProvider),
    source: source,
    language: () => ref.read(apiLanguageProvider),
  );
  ref.listen<AuthSession>(authSessionProvider, (_, next) {
    if (next is AuthLoggedIn) {
      registration.loggedIn().ignore();
    } else {
      registration.loggedOut();
    }
  }, fireImmediately: true);
  ref.listen<String>(apiLanguageProvider, (_, _) => registration.languageChanged().ignore());
  final refreshes = source.tokenRefreshes.listen(
    (token) => registration.tokenRefreshed(token).ignore(),
  );
  ref.onDispose(refreshes.cancel);
  return registration;
});
