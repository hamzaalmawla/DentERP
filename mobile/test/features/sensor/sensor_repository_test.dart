import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/sensor/model/sensor_repository.dart';

import '../../core/api/fake_adapter.dart';
import '../../core/api/test_tokens.dart';
import 'sensor_fixtures.dart';

void main() {
  late FakeAdapter server;

  ApiSensorRepository make(FakeResponse answer) {
    server = FakeAdapter((_) async => answer);
    final events = AuthSessionEvents();
    addTearDown(events.close);
    return ApiSensorRepository(
      ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: InMemoryTokenStore(tokensOf(7)),
          sessionEvents: events,
          activeRole: () => null,
          language: () => 'ar',
          adapter: server,
        ),
      ),
    );
  }

  Matcher apiError(String code) =>
      throwsA(isA<ApiError>().having((e) => e.code, 'code', code));

  test('test_us27_the_list_comes_from_the_server', () async {
    final repository = make(
      FakeResponse(200, [
        sensorImageJson(2, label: 'Patient New'),
        sensorImageJson(1),
      ]),
    );

    final images = await repository.images();

    expect(server.requests.single.method, 'GET');
    expect(server.requests.single.path, 'sensor-images/');
    expect([for (final image in images) image.id], [2, 1]);
    expect(images.first.label, 'Patient New');
    expect(images.first.thumbnailUrl, contains('2-small.jpg'));
  });

  test('an empty answer is an empty list', () async {
    expect(await make(const FakeResponse(200, <Object?>[])).images(), isEmpty);
  });

  test('test_st16_attach_sends_the_patient_and_gives_the_media', () async {
    final repository = make(
      const FakeResponse(200, {
        'id': 77,
        'kind': 'xray',
        'patient_id': 51,
        'uploaded_by_id': 7,
        'owner': null,
        'taken_at': null,
        'has_thumbnail': true,
      }),
    );

    final media = await repository.attach(2, patientId: 51);

    expect(media.id, 77);
    expect(server.requests.single.method, 'POST');
    expect(server.requests.single.path, 'sensor-images/2/attach/');
    expect(server.requests.single.data, {'patient_id': 51});
  });

  test('an image that is gone cannot be taken', () async {
    await expectLater(
      make(FakeResponse(404, errorBody('not_found'))).attach(2, patientId: 51),
      apiError('not_found'),
    );
  });

  test('test_sv16_remove_deletes_the_image', () async {
    final repository = make(const FakeResponse(204));
    await repository.remove(2);
    expect(server.requests.single.method, 'DELETE');
    expect(server.requests.single.path, 'sensor-images/2/');
  });

  test('an image somebody else removed counts as removed', () async {
    await make(FakeResponse(404, errorBody('not_found'))).remove(2);
  });

  test('a refused removal is an error', () async {
    await expectLater(
      make(FakeResponse(403, errorBody('permission_denied'))).remove(2),
      apiError('permission_denied'),
    );
  });
}
