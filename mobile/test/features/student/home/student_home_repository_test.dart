import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/student/home/model/student_home_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../../core/api/fake_adapter.dart';
import 'student_home_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late Map<String, FakeResponse> answers;
  late StudentHomeRepository repository;

  setUp(() {
    events = AuthSessionEvents();
    answers = {
      'schedule/': FakeResponse(200, [entryJson()]),
      'workcards/': FakeResponse(200, [listItemJson(), listItemJson(id: 12)]),
      'workcards/11/': FakeResponse(
        200,
        detailJson(
          cases: [
            caseJson(id: 21, steps: [stepJson(id: 1, status: 'returned')]),
          ],
        ),
      ),
      'workcards/12/': FakeResponse(200, detailJson(id: 12)),
      'notifications/': FakeResponse(200, {
        'count': 1,
        'next': null,
        'previous': null,
        'unread_count': 1,
        'results': [notificationJson()],
      }),
      'diagnoses/1/': FakeResponse(200, diagnosisJson()),
      'patients/51/': FakeResponse(200, patientRecordJson()),
    };
    adapter = FakeAdapter((options) async {
      // The longest matching path wins, so `workcards/11/` is not `workcards/`.
      final keys = answers.keys.where(options.path.endsWith).toList()
        ..sort((a, b) => b.length.compareTo(a.length));
      return answers[keys.first]!;
    });
    repository = ApiStudentHomeRepository(
      ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: InMemoryTokenStore(
            const AuthTokens(access: 'acc', refresh: 'ref'),
          ),
          sessionEvents: events,
          activeRole: () => 'student',
          language: () => 'ar',
          adapter: adapter,
        ),
      ),
    );
  });

  tearDown(() => events.close());

  test('test_st02_today_schedule_reads_get_schedule_from_today', () async {
    final entries = await repository.todaySchedule();

    expect(entries.single.chairDisplayName, '3');
    final request = adapter.to('schedule/').single;
    expect(request.method, 'GET');
    expect(request.queryParameters, isEmpty);
  });

  test('test_st02_work_cards_reads_every_card_with_its_cases', () async {
    final cards = await repository.workCards();

    expect(cards.map((c) => c.card.id), [11, 12]);
    expect(cards.first.cases.single.steps.single.status, StepStatus.returned);
    expect(adapter.to('workcards/11/').single.method, 'GET');
    expect(adapter.to('workcards/12/').single.method, 'GET');
  });

  test('test_st02_latest_notifications_reads_the_first_page', () async {
    final page = await repository.latestNotifications();

    expect(page.unreadCount, 1);
    expect(page.results.single.type, 'step_approved');
    expect(adapter.to('notifications/').single.queryParameters, {
      'page': 1,
      'page_size': StudentHomeRepository.notificationsScanned,
    });
  });

  test('test_st02_diagnosis_reads_get_diagnoses_id', () async {
    final found = await repository.diagnosis(1);

    expect(found.status, DiagnosisStatus.returned);
    expect(found.returnComment, 'أكمل السوابق المرضية');
  });

  test('test_st02_patient_reads_the_record_details', () async {
    final found = await repository.patient(51);

    expect(found.fullName, 'سامر الخطيب');
    expect(found.fileNo, '2026-0051');
  });

  test('test_st02_throws_the_api_error', () async {
    answers['schedule/'] = FakeResponse(403, errorBody('permission_denied'));

    await expectLater(
      repository.todaySchedule(),
      throwsA(
        isA<ApiError>().having((e) => e.code, 'code', 'permission_denied'),
      ),
    );
  });
}
