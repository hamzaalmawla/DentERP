import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/supervisor/referrals/model/referrals.dart';
import 'package:spu_dental/features/supervisor/referrals/model/referrals_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/referrals.dart';

import '../../../core/api/fake_adapter.dart';
import 'referrals_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late Map<String, FakeResponse> answers;
  late ReferralsRepository repository;

  setUp(() {
    events = AuthSessionEvents();
    answers = {
      'referrals/': FakeResponse(200, [
        referralJson(),
        referralJson(id: 2, status: 'accepted'),
      ]),
      'clinics/': FakeResponse(200, [clinicJson()]),
      'diagnoses/1/': FakeResponse(200, diagnosisJson()),
      'referrals/1/accept/': FakeResponse(
        200,
        referralJson(status: 'accepted'),
      ),
      'referrals/1/reject/': FakeResponse(
        200,
        referralJson(status: 'rejected', rejectReason: 'لا مقاعد'),
      ),
      'referrals/1/eligible-students/': FakeResponse(200, [
        candidateJson(),
        candidateJson(studentId: 8, completed: 3),
      ]),
      'referrals/1/assign/': FakeResponse(200, {
        ...referralJson(status: 'assigned', assignedStudentId: 7),
        'case_id': 90,
      }),
    };
    adapter = FakeAdapter((options) async {
      if (options.method == 'POST' &&
          RegExp(r'(^|/)referrals/$').hasMatch(options.path)) {
        return FakeResponse(201, referralJson(id: 40));
      }
      final match =
          answers.entries.where((a) => options.path.endsWith(a.key)).toList()
            ..sort((a, b) => b.key.length.compareTo(a.key.length));
      return match.first.value;
    });
    repository = ApiReferralsRepository(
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

  test('test_us15_inbox_reads_get_referrals_direction_in', () async {
    final referrals = await repository.referrals(
      direction: ReferralDirection.incoming,
    );

    expect(referrals.map((r) => (r.id, r.status)), [
      (1, ReferralStatus.sent),
      (2, ReferralStatus.accepted),
    ]);
    expect(referrals.first.ageDays, 2);
    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, endsWith('referrals/'));
    expect(request.queryParameters, {'direction': 'in'});
  });

  test('the sent list sends direction=out and a status filter', () async {
    await repository.referrals(
      direction: ReferralDirection.outgoing,
      status: ReferralStatus.inTreatment,
    );
    await repository.referrals();

    expect(adapter.requests.first.queryParameters, {
      'direction': 'out',
      'status': 'in_treatment',
    });
    expect(adapter.requests.last.queryParameters, isEmpty);
  });

  test('clinics sends the clinic type when one is asked for', () async {
    final clinics = await repository.clinics(type: ClinicType.treatment);
    await repository.clinics();

    expect(clinics.single.departmentId, 3);
    expect(adapter.to('clinics/').first.queryParameters, {'type': 'treatment'});
    expect(adapter.to('clinics/').last.queryParameters, isEmpty);
  });

  test('diagnosis reads GET diagnoses/{id}/ with its plan', () async {
    final diagnosis = await repository.diagnosis(1);

    expect(diagnosis.status, DiagnosisStatus.approved);
    expect(diagnosis.planItems.map((p) => p.id), [5, 6, 7, 8, 9]);
  });

  test('test_us14_create_posts_items_clinic_procedure_and_note', () async {
    final created = await repository.create(
      const ReferralCreateRequest(
        diagnosisId: 1,
        planItemIds: [5],
        toClinicId: 12,
        procedure: 'معالجة لبية',
        note: 'عاجل',
      ),
    );

    expect(created.id, 40);
    final request = adapter.to('referrals/').single;
    expect(request.method, 'POST');
    expect(request.data, {
      'diagnosis_id': 1,
      'plan_item_ids': [5],
      'to_clinic_id': 12,
      'procedure': 'معالجة لبية',
      'note': 'عاجل',
    });
  });

  test('test_us15_accept_and_reject_post_to_their_paths', () async {
    final accepted = await repository.accept(1);
    final rejected = await repository.reject(1, 'لا مقاعد');

    expect(accepted.status, ReferralStatus.accepted);
    expect(rejected.rejectReason, 'لا مقاعد');
    expect(adapter.to('referrals/1/accept/').single.method, 'POST');
    final reject = adapter.to('referrals/1/reject/').single;
    expect(reject.method, 'POST');
    expect(reject.data, {'reason': 'لا مقاعد'});
  });

  test(
    'test_us15_eligible_students_read_the_referral_list_with_progress',
    () async {
      final students = await repository.eligibleStudents(1);

      expect(students.map((s) => (s.studentId, s.completedCount)), [
        (7, 1),
        (8, 3),
      ]);
      expect(adapter.to('referrals/1/eligible-students/').single.method, 'GET');
    },
  );

  test('test_us15_assign_posts_the_student_and_returns_the_case', () async {
    final assigned = await repository.assign(1, 7);

    expect(assigned.caseId, 90);
    expect(assigned.assignedStudentId, 7);
    final request = adapter.to('referrals/1/assign/').single;
    expect(request.method, 'POST');
    expect(request.data, {'student_id': 7});
  });

  test('a refused action is thrown as the API error with its code', () async {
    answers['referrals/1/assign/'] = const FakeResponse(400, {
      'code': 'student_not_eligible',
      'message': 'The student is not enrolled this term.',
      'details': {'field': 'student_id'},
    });

    await expectLater(
      repository.assign(1, 9),
      throwsA(
        isA<ApiError>().having((e) => e.code, 'code', 'student_not_eligible'),
      ),
    );
  });
}
