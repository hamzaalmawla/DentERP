import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_interceptors.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/core/api/app_environment.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';

import 'fake_adapter.dart';

void main() {
  group('headers on every request', () {
    late FakeAdapter adapter;
    late InMemoryTokenStore store;
    late AuthSessionEvents events;
    String? role;
    var language = 'ar';
    late ApiClient client;

    setUp(() {
      adapter = FakeAdapter((_) async => const FakeResponse(200, <String, Object?>{}));
      store = InMemoryTokenStore(const AuthTokens(access: 'acc', refresh: 'ref'));
      events = AuthSessionEvents();
      role = 'supervisor';
      language = 'ar';
      client = ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: store,
          sessionEvents: events,
          activeRole: () => role,
          language: () => language,
          adapter: adapter,
        ),
      );
    });

    tearDown(() => events.close());

    test('every method sends the token, the active role and the language', () async {
      await client.get('patients/', query: {'page': 2});
      await client.post('steps/1/submit/', data: {'note': 'x'});
      await client.patch('diagnoses/1/', data: <String, Object?>{});
      await client.put('x/', data: <String, Object?>{});
      await client.delete('y/');

      expect(adapter.requests, hasLength(5));
      for (final request in adapter.requests) {
        expect(request.headers['Authorization'], 'Bearer acc');
        expect(request.headers[activeRoleHeader], 'supervisor');
        expect(request.headers['Accept-Language'], 'ar');
        expect(request.uri.toString(), startsWith('http://api.test/api/v1/'));
      }
      expect(adapter.requests.first.uri.toString(), 'http://api.test/api/v1/patients/?page=2');
    });

    test('the headers follow the current role, language and token', () async {
      role = null;
      language = 'en';
      await store.save(const AuthTokens(access: 'acc2', refresh: 'ref2'));

      await client.get('me/');

      final request = adapter.requests.single;
      expect(request.headers['Authorization'], 'Bearer acc2');
      expect(request.headers.containsKey(activeRoleHeader), isFalse);
      expect(request.headers['Accept-Language'], 'en');
    });

    test('no Authorization header without tokens or on an unauthenticated call', () async {
      await client.post('auth/login/', data: {'username': 'u'}, authenticated: false);
      await store.clear();
      await client.get('lookups/');

      for (final request in adapter.requests) {
        expect(request.headers.containsKey('Authorization'), isFalse);
        expect(request.headers['Accept-Language'], 'ar');
      }
    });
  });

  test('the providers build one client with the selected role and language', () async {
    final container = ProviderContainer(
      overrides: [
        tokenStoreProvider.overrideWithValue(
          InMemoryTokenStore(const AuthTokens(access: 'acc', refresh: 'ref')),
        ),
      ],
    );
    addTearDown(container.dispose);
    final adapter = FakeAdapter((_) async => const FakeResponse(200, <String, Object?>{}));
    container.read(dioProvider).httpClientAdapter = adapter;

    expect(container.read(dioProvider).options.baseUrl, AppEnvironment.dev.baseUrl);
    expect(identical(container.read(dioProvider), container.read(dioProvider)), isTrue);

    await container.read(apiClientProvider).get('me/');
    container.read(apiActiveRoleProvider.notifier).select('student');
    container.read(apiLanguageProvider.notifier).select('en');
    await container.read(apiClientProvider).get('me/');

    expect(adapter.requests.first.headers['Accept-Language'], 'ar');
    expect(adapter.requests.first.headers.containsKey(activeRoleHeader), isFalse);
    expect(adapter.requests.last.headers['Accept-Language'], 'en');
    expect(adapter.requests.last.headers[activeRoleHeader], 'student');
    expect(adapter.requests.last.headers['Authorization'], 'Bearer acc');
  });

  test('environments: dev is the Android emulator host, unknown names fall back to dev', () {
    expect(AppEnvironment.dev.baseUrl, 'http://10.0.2.2:8000/api/v1/');
    expect(AppEnvironment.byName('staging'), AppEnvironment.staging);
    expect(AppEnvironment.staging.baseUrl, endsWith('/api/v1/'));
    expect(AppEnvironment.byName(''), AppEnvironment.dev);
    expect(AppEnvironment.byName('nope'), AppEnvironment.dev);
  });
}
