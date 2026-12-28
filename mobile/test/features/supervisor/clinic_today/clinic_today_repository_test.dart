import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/supervisor/clinic_today/model/clinic_today_repository.dart';
import 'package:spu_dental/shared/models/scheduling.dart';

import '../../../core/api/fake_adapter.dart';
import 'clinic_today_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late Map<String, FakeResponse> answers;
  late ClinicTodayRepository repository;

  setUp(() {
    events = AuthSessionEvents();
    answers = {
      'clinics/mine/': FakeResponse(200, [clinicJson(), clinicJson(id: 9)]),
      'clinics/4/today/': FakeResponse(200, dayJson()),
      'attendance/': FakeResponse(200, [
        assignmentJson(),
        assignmentJson(id: 101, present: false),
      ]),
      'assignments/100/move/': FakeResponse(200, assignmentJson(chairId: 12)),
    };
    adapter = FakeAdapter((options) async {
      final match =
          answers.entries.where((a) => options.path.endsWith(a.key)).toList()
            ..sort((a, b) => b.key.length.compareTo(a.key.length));
      return match.first.value;
    });
    repository = ApiClinicTodayRepository(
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

  test('clinics reads GET clinics/mine/', () async {
    final clinics = await repository.clinics();

    expect(clinics.map((c) => c.id), [4, 9]);
    expect(adapter.to('clinics/mine/').single.method, 'GET');
  });

  test('day reads GET clinics/{id}/today/ with the date', () async {
    final day = await repository.day(4, DateTime(2026, 12, 3));

    expect(day.clinicId, 4);
    expect(day.cells, hasLength(4));
    final request = adapter.to('clinics/4/today/').single;
    expect(request.method, 'GET');
    expect(request.queryParameters, {'date': '2026-12-03'});
  });

  test('markAttendance sends every mark in one POST attendance/', () async {
    final saved = await repository.markAttendance(const [
      AttendanceMark(assignmentId: 100, present: true),
      AttendanceMark(assignmentId: 101, present: false),
    ]);

    expect(saved.map((a) => (a.id, a.present)), [(100, true), (101, false)]);
    final request = adapter.to('attendance/').single;
    expect(request.method, 'POST');
    expect(request.data, {
      'marks': [
        {'assignment_id': 100, 'present': true},
        {'assignment_id': 101, 'present': false},
      ],
    });
  });

  test('move sends the chair to POST assignments/{id}/move/', () async {
    final moved = await repository.move(100, 12);

    expect(moved.chairId, 12);
    final request = adapter.to('assignments/100/move/').single;
    expect(request.method, 'POST');
    expect(request.data, {'chair_id': 12});
  });

  test('a refusal is thrown as an ApiError with its code', () async {
    answers['assignments/100/move/'] = const FakeResponse(409, {
      'code': 'chair_taken',
      'message': 'taken',
      'details': <String, Object?>{},
    });

    await expectLater(
      repository.move(100, 12),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'chair_taken')),
    );
  });
}
