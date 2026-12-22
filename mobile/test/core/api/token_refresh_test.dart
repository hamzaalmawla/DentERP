import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_refresher.dart';
import 'package:spu_dental/core/api/token_store.dart';

import 'fake_adapter.dart';
import 'test_tokens.dart';

const _old = AuthTokens(access: 'old-access', refresh: 'old-refresh');
const _new = AuthTokens(access: 'new-access', refresh: 'new-refresh');

void main() {
  late InMemoryTokenStore store;
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late ApiClient client;
  late int loggedOut;
  late StreamSubscription<void> subscription;

  /// The fake backend: `new-access` is valid, any other token is expired; [refresh] answers
  /// `POST auth/refresh/`.
  void serve(Future<FakeResponse> Function(RequestOptions) refresh) {
    adapter.handler = (options) {
      if (options.path == TokenRefresher.refreshPath) return refresh(options);
      if (options.headers['Authorization'] == 'Bearer ${_new.access}') {
        return Future.value(FakeResponse(200, <String, Object?>{'path': options.path}));
      }
      return Future.value(FakeResponse(401, errorBody('token_not_valid', 'Token is expired')));
    };
  }

  setUp(() {
    store = InMemoryTokenStore(_old);
    events = AuthSessionEvents();
    loggedOut = 0;
    subscription = events.loggedOut.listen((_) => loggedOut++);
    adapter = FakeAdapter((_) async => const FakeResponse(200));
    client = ApiClient(
      createApiDio(
        baseUrl: 'http://api.test/api/v1/',
        tokenStore: store,
        sessionEvents: events,
        activeRole: () => null,
        language: () => 'ar',
        adapter: adapter,
      ),
    );
  });

  tearDown(() async {
    await subscription.cancel();
    await events.close();
  });

  test('an expired token is refreshed once and every queued request is replayed', () async {
    final refreshAnswer = Completer<FakeResponse>();
    serve((_) => refreshAnswer.future);

    // Three requests leave with the expired token and get 401.
    final first = [client.get('a/'), client.get('b/'), client.get('c/')];
    await pumpEventQueue();
    expect(adapter.to(TokenRefresher.refreshPath), hasLength(1));

    // A request made while the refresh runs waits for it instead of leaving.
    final queued = client.get('d/');
    await pumpEventQueue();
    expect(adapter.to('d/'), isEmpty);

    refreshAnswer.complete(
      const FakeResponse(200, <String, Object?>{'access': 'new-access', 'refresh': 'new-refresh'}),
    );
    final results = await Future.wait([...first, queued]);

    expect(results.map((r) => (r! as Map)['path']), ['a/', 'b/', 'c/', 'd/']);
    expect(adapter.to(TokenRefresher.refreshPath), hasLength(1), reason: 'one refresh only');
    expect(adapter.to(TokenRefresher.refreshPath).single.data, {'refresh': 'old-refresh'});
    expect(adapter.to('d/').map((r) => r.headers['Authorization']), ['Bearer new-access']);
    for (final path in ['a/', 'b/', 'c/']) {
      expect(adapter.to(path).map((r) => r.headers['Authorization']), [
        'Bearer old-access',
        'Bearer new-access',
      ]);
    }
    expect(await store.read(), _new);
    expect(loggedOut, 0);
  });

  test('a 401 after another request already refreshed replays without a second refresh', () async {
    serve((_) async => const FakeResponse(200, {'access': 'new-access', 'refresh': 'new-refresh'}));
    final release = Completer<void>();
    final backend = adapter.handler;
    adapter.handler = (options) async {
      // The slow request's 401 arrives only after the other request refreshed.
      if (options.path == 'slow/' && options.headers['Authorization'] == 'Bearer old-access') {
        await release.future;
      }
      return backend(options);
    };

    final slow = client.get('slow/');
    await pumpEventQueue();
    await client.get('fast/');
    expect(await store.read(), _new);
    release.complete();

    expect(await slow, {'path': 'slow/'});
    expect(adapter.to(TokenRefresher.refreshPath), hasLength(1), reason: 'one refresh only');
    expect(adapter.to('slow/').map((r) => r.headers['Authorization']), [
      'Bearer old-access',
      'Bearer new-access',
    ]);
  });

  test('a refused refresh clears the tokens and emits logged-out once', () async {
    serve((_) async => FakeResponse(400, errorBody('token_invalid')));

    final failures = await Future.wait([
      for (final path in ['a/', 'b/'])
        client.get(path).then<Object?>((_) => null, onError: (Object e) => e),
    ]);
    await pumpEventQueue();

    for (final failure in failures) {
      expect(failure, isA<ApiError>().having((e) => e.code, 'code', 'token_not_valid'));
    }
    expect(adapter.to(TokenRefresher.refreshPath), hasLength(1));
    expect(await store.read(), isNull);
    expect(loggedOut, 1);

    // Later requests leave without a token and do not try to refresh again.
    await expectLater(client.get('c/'), throwsA(isA<ApiError>()));
    expect(adapter.to('c/').single.headers.containsKey('Authorization'), isFalse);
    expect(adapter.to(TokenRefresher.refreshPath), hasLength(1));
    expect(loggedOut, 1);
  });

  test('a refresh that cannot reach the server keeps the tokens and does not log out', () async {
    serve(
      (options) async =>
          throw DioException.connectionError(requestOptions: options, reason: 'offline'),
    );

    await expectLater(
      client.get('a/'),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', ApiError.networkError)),
    );
    expect(await store.read(), _old);
    expect(loggedOut, 0);
  });

  test('a replayed request that gets 401 again is not refreshed a second time', () async {
    adapter.handler = (options) async {
      if (options.path == TokenRefresher.refreshPath) {
        return const FakeResponse(200, {'access': 'new-access', 'refresh': 'new-refresh'});
      }
      return FakeResponse(401, errorBody('token_not_valid'));
    };

    await expectLater(
      client.get('a/'),
      throwsA(isA<ApiError>().having((e) => e.statusCode, 'status', 401)),
    );
    expect(adapter.to('a/'), hasLength(2));
    expect(adapter.to(TokenRefresher.refreshPath), hasLength(1));
  });

  test('a 401 to a request sent without a token is not refreshed', () async {
    adapter.handler = (_) async => FakeResponse(401, errorBody('not_authenticated'));
    await store.clear();

    await expectLater(
      client.get('a/'),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'not_authenticated')),
    );
    expect(adapter.to(TokenRefresher.refreshPath), isEmpty);
  });

  group('a phone two users share', () {
    /// User 7's request gets a 401 and its refresh is on the way; then [change] happens and
    /// the refresh ends with [answer].
    Future<void> refreshDuring(Future<void> Function() change, FakeResponse answer) async {
      await store.save(tokensOf(7));
      final refreshed = Completer<FakeResponse>();
      adapter.handler = (options) => options.path == TokenRefresher.refreshPath
          ? refreshed.future
          : Future.value(FakeResponse(401, errorBody('token_not_valid')));
      final request = client.get('a/').then<Object?>((_) => null, onError: (Object e) => e);
      await pumpEventQueue();
      expect(adapter.to(TokenRefresher.refreshPath), hasLength(1));
      await change();
      refreshed.complete(answer);
      expect(await request, isA<ApiError>());
      await pumpEventQueue();
      expect(adapter.to('a/'), hasLength(1), reason: 'not replayed as another user');
    }

    final again = tokensOf(7, version: 2);
    final accepted = FakeResponse(200, {'access': again.access, 'refresh': again.refresh});

    test('a refresh that ends after a logout does not log the user in again', () async {
      await refreshDuring(store.clear, accepted);
      expect(await store.read(), isNull);
    });

    test('nor does it replace the tokens of the next user', () async {
      await refreshDuring(() => store.save(tokensOf(8)), accepted);
      expect(await store.read(), tokensOf(8));
    });

    test('and its refusal does not log the next user out', () async {
      await refreshDuring(
        () => store.save(tokensOf(8)),
        FakeResponse(401, errorBody('token_invalid')),
      );
      expect(await store.read(), tokensOf(8));
      expect(loggedOut, 0);
    });

    test('a late 401 is not replayed as the next user', () async {
      await store.save(tokensOf(7));
      final late401 = Completer<FakeResponse>();
      adapter.handler = (_) => late401.future;
      final request = client.get('a/').then<Object?>((_) => null, onError: (Object e) => e);
      await pumpEventQueue();
      await store.save(tokensOf(8));
      late401.complete(FakeResponse(401, errorBody('token_not_valid')));
      expect(await request, isA<ApiError>());
      expect(adapter.requests, hasLength(1));
    });
  });
}
