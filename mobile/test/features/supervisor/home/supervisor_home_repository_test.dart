import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/supervisor/home/model/supervisor_home_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../../core/api/fake_adapter.dart';
import '../step_review/step_review_fixtures.dart' show caseToCompleteJson;
import 'supervisor_home_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late Map<String, FakeResponse> answers;
  late SupervisorHomeRepository repository;

  setUp(() {
    events = AuthSessionEvents();
    answers = {
      'approvals/': FakeResponse(200, [
        approvalJson(type: 'diagnosis'),
        approvalJson(id: 2),
      ]),
      'schedule/': FakeResponse(200, [entryJson()]),
      'referrals/': FakeResponse(200, [referralJson()]),
      'diagnosis-queue/': FakeResponse(200, [queueJson(), queueJson(id: 2)]),
      'cases/to-complete/': FakeResponse(200, [caseToCompleteJson()]),
      'diagnoses/to-refer/': FakeResponse(200, [
        toReferJson(),
        toReferJson(id: 2),
      ]),
    };
    adapter = FakeAdapter(
      (options) async =>
          answers.entries.firstWhere((a) => options.path.endsWith(a.key)).value,
    );
    repository = ApiSupervisorHomeRepository(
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

  test('test_sv02_approvals_reads_get_approvals_without_filters', () async {
    final items = await repository.approvals();

    expect(items.map((i) => i.type), [
      ApprovalItemType.diagnosis,
      ApprovalItemType.step,
    ]);
    final request = adapter.to('approvals/').single;
    expect(request.method, 'GET');
    expect(request.queryParameters, isEmpty);
  });

  test('test_sv02_today_schedule_reads_get_schedule_for_today', () async {
    final entries = await repository.todaySchedule();

    expect(entries.single.clinicId, 4);
    expect(adapter.to('schedule/').single.queryParameters, isEmpty);
  });

  test('test_sv08_the_cases_to_confirm_come_from_their_own_list', () async {
    expect((await repository.casesToComplete()).single.id, 9);
    expect(adapter.to('cases/to-complete/').single.method, 'GET');
  });

  test('test_sv02_new_referrals_reads_the_inbox_still_sent', () async {
    final referrals = await repository.newReferrals();

    expect(referrals.single.status, ReferralStatus.sent);
    expect(adapter.to('referrals/').single.queryParameters, {
      'direction': 'in',
      'status': 'sent',
    });
  });

  test('test_sv02_diagnosis_queue_reads_get_diagnosis_queue', () async {
    final queue = await repository.diagnosisQueue();

    expect(queue.map((q) => q.id), [1, 2]);
    expect(queue.first.patient.fileNo, 'P-001');
    expect(adapter.to('diagnosis-queue/').single.method, 'GET');
  });

  test('test_sv05_the_diagnoses_to_refer_are_read', () async {
    final found = await repository.diagnosesToRefer();

    expect(found.map((d) => d.id), [1, 2]);
    expect(adapter.to('diagnoses/to-refer/').single.method, 'GET');
  });

  test('test_sv02_throws_the_api_error', () async {
    answers['approvals/'] = FakeResponse(403, errorBody('permission_denied'));

    await expectLater(
      repository.approvals(),
      throwsA(
        isA<ApiError>().having((e) => e.code, 'code', 'permission_denied'),
      ),
    );
  });
}
