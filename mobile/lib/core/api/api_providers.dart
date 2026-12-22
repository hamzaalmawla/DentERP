import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';
import 'app_environment.dart';
import 'auth_session_events.dart';
import 'logged_in_user.dart';
import 'token_store.dart';

/// The backend in use (`--dart-define=APP_ENV`).
final appEnvironmentProvider = Provider<AppEnvironment>((ref) => AppEnvironment.fromDefine());

/// Where the tokens live. The auth feature overrides it with secure storage.
final tokenStoreProvider = Provider<TokenStore>((ref) => InMemoryTokenStore());

/// The id of the user who is logged in now, read again each time: null when nobody is, or
/// when it cannot be known. What a user keeps on the phone is matched to it.
final loggedInUserProvider = Provider<Future<int?> Function()>(
  (ref) => () async {
    try {
      final tokens = await ref.read(tokenStoreProvider).read();
      return userIdOfToken(tokens?.access);
    } on Object {
      return null;
    }
  },
);

/// The role sent in `X-Active-Role`; null for a user with one role. Set by the auth feature.
final apiActiveRoleProvider = NotifierProvider<ApiActiveRole, String?>(ApiActiveRole.new);

/// The language sent in `Accept-Language`: `ar` (the default) or `en`.
final apiLanguageProvider = NotifierProvider<ApiLanguage, String>(ApiLanguage.new);

/// Fires when the session ends because the refresh token was refused.
final authSessionEventsProvider = Provider<AuthSessionEvents>((ref) {
  final events = AuthSessionEvents();
  ref.onDispose(events.close);
  return events;
});

/// The one dio of the app. Use [apiClientProvider] outside `lib/core/api/`.
final dioProvider = Provider<Dio>((ref) {
  final dio = createApiDio(
    baseUrl: ref.watch(appEnvironmentProvider).baseUrl,
    tokenStore: ref.watch(tokenStoreProvider),
    sessionEvents: ref.watch(authSessionEventsProvider),
    activeRole: () => ref.read(apiActiveRoleProvider),
    language: () => ref.read(apiLanguageProvider),
  );
  ref.onDispose(dio.close);
  return dio;
});

/// What repositories use to call the API.
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(ref.watch(dioProvider)));

class ApiActiveRole extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? role) => state = role;
}

class ApiLanguage extends Notifier<String> {
  @override
  String build() => 'ar';

  void select(String languageCode) => state = languageCode;
}
