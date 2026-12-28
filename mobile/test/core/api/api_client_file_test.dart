import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_refresher.dart';
import 'package:spu_dental/core/api/token_store.dart';

import 'fake_adapter.dart';
import 'test_tokens.dart';

void main() {
  final old = tokensOf(7);
  final fresh = tokensOf(7, version: 2);
  final other = tokensOf(8);
  late Directory temp;
  late File photo;
  late InMemoryTokenStore store;
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late ApiClient client;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('api_file_');
    photo = File('${temp.path}/photo.jpg')..writeAsBytesSync(List<int>.filled(1024, 7));
    store = InMemoryTokenStore(old);
    events = AuthSessionEvents();
    adapter = FakeAdapter((_) async => const FakeResponse(201, {'id': 9}));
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
    await events.close();
    temp.deleteSync(recursive: true);
  });

  test('postFile sends the file, the fields without nulls, and the headers', () async {
    final body = await client.postFile(
      'media/',
      bytes: photo.readAsBytesSync(), fileName: 'k.jpg',
      onlyAsUser: 7,
      fields: {'kind': 'photo', 'patient_id': 4, 'taken_at': null},
      headers: {'Idempotency-Key': 'k1'},
    );

    expect(body, {'id': 9});
    final request = adapter.requests.single;
    expect(request.headers['Idempotency-Key'], 'k1');
    final form = request.data as FormData;
    expect(Map.fromEntries(form.fields), {'kind': 'photo', 'patient_id': '4'});
    expect(form.files.single.key, 'file');
    expect(form.files.single.value.length, 1024);
  });

  test('an upload sent with an expired token is replayed after the refresh', () async {
    adapter.handler = (options) async {
      if (options.path == TokenRefresher.refreshPath) {
        return FakeResponse(200, {'access': fresh.access, 'refresh': fresh.refresh});
      }
      if (options.headers['Authorization'] == 'Bearer ${fresh.access}') {
        return const FakeResponse(201, {'id': 9});
      }
      return FakeResponse(401, errorBody('token_not_valid'));
    };

    final body = await client.postFile(
      'media/',
      bytes: photo.readAsBytesSync(), fileName: 'k.jpg',
      onlyAsUser: 7,
      fields: {'kind': 'xray'},
      headers: {'Idempotency-Key': 'k2'},
    );

    expect(body, {'id': 9});
    final uploads = adapter.to('media/');
    expect(uploads, hasLength(2));
    expect(uploads.last.headers['Idempotency-Key'], 'k2');
    expect((uploads.last.data as FormData).files.single.value.length, 1024);
  });

  group('an upload goes as its own user or not at all', () {
    Future<Object?> send() =>
        client.postFile('media/', bytes: photo.readAsBytesSync(), fileName: 'k.jpg', onlyAsUser: 7).then<Object?>(
          (_) => null,
          onError: (Object error) => error,
        );
    final cancelled = isA<ApiError>().having((e) => e.code, 'code', ApiError.cancelled);

    test('not with the token of another user, nor with none', () async {
      await store.save(other);
      expect(await send(), cancelled);
      await store.clear();
      expect(await send(), cancelled);
      expect(adapter.requests, isEmpty);
    });

    test('not when another user logs in while it waits for a token refresh', () async {
      final refreshed = Completer<FakeResponse>();
      adapter.handler = (options) async => options.path == TokenRefresher.refreshPath
          ? refreshed.future
          : FakeResponse(401, errorBody('token_not_valid'));
      final first = send();
      while (adapter.to(TokenRefresher.refreshPath).isEmpty) {
        await Future<void>.delayed(Duration.zero);
      }
      final waiting = send();
      await pumpEventQueue();

      await store.save(other);
      refreshed.complete(
        FakeResponse(200, {'access': fresh.access, 'refresh': fresh.refresh}),
      );

      expect(await first, isA<ApiError>());
      expect(await waiting, cancelled);
      expect(adapter.to('media/'), hasLength(1), reason: 'only the first, as user 7');
      expect(await store.read(), other, reason: 'the new user stays logged in');
    });

    test('not when it is replayed after another user logged in', () async {
      final answer = Completer<void>();
      adapter.handler = (options) async {
        await answer.future;
        return FakeResponse(401, errorBody('token_not_valid'));
      };
      final sent = send();
      while (adapter.requests.isEmpty) {
        await Future<void>.delayed(Duration.zero);
      }

      await store.save(other);
      answer.complete();

      expect(await sent, isA<ApiError>());
      expect(adapter.requests, hasLength(1));
      expect(adapter.requests.single.headers['Authorization'], 'Bearer ${old.access}');
    });
  });
}
