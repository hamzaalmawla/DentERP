import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/supervisor/chairs_now/model/chairs_now_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../../core/api/fake_adapter.dart';
import 'chairs_now_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late Map<String, FakeResponse> answers;
  late ChairsNowRepository repository;

  setUp(() {
    events = AuthSessionEvents();
    answers = {
      'clinics/': FakeResponse(200, [clinicJson(), clinicJson(id: 9)]),
      'clinics/4/chairs/now/': FakeResponse(200, clinicNowJson()),
      'clinics/4/seatable-students/': FakeResponse(200, [
        seatableJson(plannedChairId: 14),
        seatableJson(id: 7, chairId: 12),
      ]),
      'chairs/11/seat/': FakeResponse(
        201,
        occupancyJson(studentIds: [20, 21]),
      ),
      'chairs/12/free/': FakeResponse(
        200,
        occupancyJson(chairId: 12, studentIds: [7, 8], freed: true),
      ),
    };
    adapter = FakeAdapter((options) async {
      final match =
          answers.entries.where((a) => options.path.endsWith(a.key)).toList()
            ..sort((a, b) => b.key.length.compareTo(a.key.length));
      return match.first.value;
    });
    repository = ApiChairsNowRepository(
      ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: InMemoryTokenStore(
            const AuthTokens(access: 'acc', refresh: 'ref'),
          ),
          sessionEvents: events,
          activeRole: () => 'supervisor',
          language: () => 'ar',
          adapter: adapter,
        ),
      ),
    );
  });

  tearDown(() => events.close());

  test('clinics reads GET clinics/', () async {
    final clinics = await repository.clinics();

    expect(clinics.map((c) => c.id), [4, 9]);
    expect(adapter.to('clinics/').single.method, 'GET');
  });

  test('chairsNow reads GET clinics/{id}/chairs/now/', () async {
    final now = await repository.chairsNow(4);

    expect(now.id, 4);
    expect(now.closed, isFalse);
    expect(now.chairs, hasLength(4));
    final busy = now.chairs.firstWhere((c) => c.id == 12);
    expect(busy.state, ChairState.busy);
    expect(busy.students.map((s) => s.id), [7, 8]);
    expect(busy.seatedAt, DateTime.parse(seatedAtJson));
    expect(adapter.to('clinics/4/chairs/now/').single.method, 'GET');
  });

  test('seatableStudents reads GET clinics/{id}/seatable-students/', () async {
    final students = await repository.seatableStudents(4);

    expect(students.map((s) => (s.id, s.plannedChairId, s.chairId)), [
      (20, 14, null),
      (7, null, 12),
    ]);
    final request = adapter.to('clinics/4/seatable-students/').single;
    expect(request.method, 'GET');
    expect(request.queryParameters, isEmpty);
  });

  test('seatableStudents sends the search as q', () async {
    await repository.seatableStudents(4, query: ' رنا ');

    final request = adapter.to('clinics/4/seatable-students/').single;
    expect(request.queryParameters, {'q': 'رنا'});
  });

  test('seat sends the students to POST chairs/{id}/seat/', () async {
    final occupancy = await repository.seat(11, [20, 21]);

    expect(occupancy.chairId, 11);
    expect(occupancy.studentIds, [20, 21]);
    final request = adapter.to('chairs/11/seat/').single;
    expect(request.method, 'POST');
    expect(request.data, {
      'student_ids': [20, 21],
    });
  });

  test('free calls POST chairs/{id}/free/', () async {
    final occupancy = await repository.free(12);

    expect(occupancy.endReason, EndReason.freed);
    expect(adapter.to('chairs/12/free/').single.method, 'POST');
  });

  test('a refusal is thrown as an ApiError with its code', () async {
    answers['chairs/11/seat/'] = const FakeResponse(409, {
      'code': 'chair_busy',
      'message': 'busy',
      'details': <String, Object?>{},
    });

    await expectLater(
      repository.seat(11, [20]),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'chair_busy')),
    );
  });
}
