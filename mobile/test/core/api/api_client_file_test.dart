import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_refresher.dart';
import 'package:spu_dental/core/api/token_store.dart';

import 'fake_adapter.dart';

void main() {
  late Directory temp;
  late File photo;
  late InMemoryTokenStore store;
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late ApiClient client;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('api_file_');
    photo = File('${temp.path}/photo.jpg')..writeAsBytesSync(List<int>.filled(1024, 7));
    store = InMemoryTokenStore(const AuthTokens(access: 'old', refresh: 'r'));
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
      filePath: photo.path,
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
        return const FakeResponse(200, {'access': 'new', 'refresh': 'r2'});
      }
      if (options.headers['Authorization'] == 'Bearer new') {
        return const FakeResponse(201, {'id': 9});
      }
      return FakeResponse(401, errorBody('token_not_valid'));
    };

    final body = await client.postFile(
      'media/',
      filePath: photo.path,
      fields: {'kind': 'xray'},
      headers: {'Idempotency-Key': 'k2'},
    );

    expect(body, {'id': 9});
    final uploads = adapter.to('media/');
    expect(uploads, hasLength(2));
    expect(uploads.last.headers['Idempotency-Key'], 'k2');
    expect((uploads.last.data as FormData).files.single.value.length, 1024);
  });
}
