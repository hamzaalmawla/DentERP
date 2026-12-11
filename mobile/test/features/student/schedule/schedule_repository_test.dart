import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/student/schedule/model/schedule_repository.dart';

import '../../../core/api/fake_adapter.dart';
import 'schedule_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late FakeResponse answer;
  late ScheduleRepository repository;

  setUp(() {
    events = AuthSessionEvents();
    answer = FakeResponse(200, [entryJson(), entryJson(assignmentId: 2, day: '2026-12-13')]);
    adapter = FakeAdapter((_) async => answer);
    repository = ApiScheduleRepository(
      ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: InMemoryTokenStore(const AuthTokens(access: 'acc', refresh: 'ref')),
          sessionEvents: events,
          activeRole: () => 'student',
          language: () => 'ar',
          adapter: adapter,
        ),
      ),
    );
  });

  tearDown(() => events.close());

  test('test_st12_load_reads_get_schedule_from_today', () async {
    final entries = await repository.load();

    expect(entries.map((e) => e.assignmentId), [1, 2]);
    expect(entries.first.chairDisplayName, '3');
    expect(entries.first.day, DateTime(2026, 12, 12));
    final request = adapter.to('schedule/').single;
    expect(request.method, 'GET');
    expect(request.queryParameters, isEmpty);
  });

  test('test_st12_load_from_a_day_sends_the_date', () async {
    await repository.load(from: DateTime(2026, 12, 20, 15));

    expect(adapter.to('schedule/').single.queryParameters, {'date': '2026-12-20'});
  });

  test('test_st12_load_throws_the_api_error', () async {
    answer = FakeResponse(403, errorBody('permission_denied'));

    await expectLater(
      repository.load(),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'permission_denied')),
    );
  });
}
