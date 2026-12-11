import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';

import 'fake_adapter.dart';

void main() {
  late FakeAdapter adapter;
  late AuthSessionEvents events;
  late ApiClient client;

  setUp(() {
    adapter = FakeAdapter((_) async => const FakeResponse(200, <String, Object?>{}));
    events = AuthSessionEvents();
    client = ApiClient(
      createApiDio(
        baseUrl: 'http://api.test/api/v1/',
        tokenStore: InMemoryTokenStore(const AuthTokens(access: 'acc', refresh: 'ref')),
        sessionEvents: events,
        activeRole: () => null,
        language: () => 'ar',
        adapter: adapter,
      ),
    );
  });

  tearDown(() => events.close());

  test('without an ETag it sends no If-None-Match and returns the body and the ETag', () async {
    adapter.handler = (_) async =>
        const FakeResponse(200, {'version': 3}, {'etag': '"lookups-3-ar"'});

    final result = await client.getIfChanged('lookups/');

    expect(adapter.requests.single.headers.containsKey('If-None-Match'), isFalse);
    expect(result.notModified, isFalse);
    expect(result.data, {'version': 3});
    expect(result.etag, '"lookups-3-ar"');
  });

  test('with an ETag it sends If-None-Match, and a 304 comes back as not modified', () async {
    adapter.handler = (_) async => const FakeResponse(304, null, {'etag': '"lookups-3-ar"'});

    final result = await client.getIfChanged('lookups/', etag: '"lookups-3-ar"');

    expect(adapter.requests.single.headers['If-None-Match'], '"lookups-3-ar"');
    expect(result.notModified, isTrue);
    expect(result.data, isNull);
  });

  test('an error answer is still thrown as an ApiError', () async {
    adapter.handler = (_) async => FakeResponse(403, errorBody('forbidden'));

    expect(
      () => client.getIfChanged('lookups/'),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'forbidden')),
    );
  });
}
