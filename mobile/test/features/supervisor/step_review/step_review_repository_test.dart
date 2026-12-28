import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/supervisor/step_review/model/step_review_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/workcards.dart';

import '../../../core/api/fake_adapter.dart';
import 'step_review_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late Map<String, FakeResponse> answers;
  late StepReviewRepository repository;

  setUp(() {
    events = AuthSessionEvents();
    answers = {
      'cases/9/': FakeResponse(200, caseDetailJson()),
      'cases/to-complete/': FakeResponse(200, [caseToCompleteJson()]),
      'patients/51/': FakeResponse(200, patientRecordJson()),
      'media/80/': FakeResponse(200, photoJson()),
      'steps/21/approve/': FakeResponse(
        200,
        stepJson(status: 'approved', gradeValue: '8.50'),
      ),
      'steps/21/return/': FakeResponse(
        200,
        stepJson(status: 'returned', comment: 'الصورة غير واضحة'),
      ),
      'steps/21/xrays/': FakeResponse(200, stepJson(media: [80, 81, 902])),
      'cases/9/complete/': FakeResponse(
        200,
        caseDetailJson(
          step: stepJson(status: 'approved', gradeValue: '8.50'),
          caseStatus: 'completed',
          readyToComplete: false,
        ),
      ),
    };
    adapter = FakeAdapter((options) async {
      final match =
          answers.entries.where((a) => options.path.endsWith(a.key)).toList()
            ..sort((a, b) => b.key.length.compareTo(a.key.length));
      return match.first.value;
    });
    repository = ApiStepReviewRepository(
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

  test('test_sv07_case_patient_and_photo_are_read', () async {
    final detail = await repository.caseDetail(9);
    final patient = await repository.patient(detail.caseRecord.patientId);
    final photo = await repository.media(detail.steps.last.mediaIds.first);

    expect(detail.steps.map((s) => (s.order, s.status)), [
      (1, StepStatus.approved),
      (2, StepStatus.submitted),
    ]);
    expect(detail.steps.last.gradingSchemeId, 1);
    expect(detail.readyToComplete, isFalse);
    expect(adapter.to('cases/9/').single.method, 'GET');
    expect(patient.patient.fullName, 'سامر الخطيب');
    expect(photo.url, 'https://storage.test/photo-80.jpg');
  });

  test('test_us07_approve_posts_a_numeric_grade_as_grade_value', () async {
    final step = await repository.approve(
      21,
      const StepApproveRequest(gradeValue: '8.5'),
    );

    expect(step.status, StepStatus.approved);
    final request = adapter.to('steps/21/approve/').single;
    expect(request.method, 'POST');
    expect(request.data, {
      'grade_value': '8.5',
      'grade_code': '',
      'comment': '',
    });
  });

  test('test_us07_approve_posts_a_code_grade_as_grade_code', () async {
    await repository.approve(21, const StepApproveRequest(gradeCode: 'pass'));

    expect(adapter.to('steps/21/approve/').single.data, {
      'grade_code': 'pass',
      'comment': '',
    });
  });

  test('test_us07_return_posts_the_comment', () async {
    final step = await repository.returnToStudent(21, 'الصورة غير واضحة');

    expect(step.status, StepStatus.returned);
    final request = adapter.to('steps/21/return/').single;
    expect(request.method, 'POST');
    expect(request.data, {'comment': 'الصورة غير واضحة'});
  });

  test('test_us16_complete_posts_to_the_case_and_reads_the_case', () async {
    final detail = await repository.complete(9);

    expect(detail.caseRecord.status, CaseStatus.completed);
    expect(detail.readyToComplete, isFalse);
    expect(adapter.to('cases/9/complete/').single.method, 'POST');
  });

  test('a wrong grade is thrown as the API error with its code', () async {
    answers['steps/21/approve/'] = const FakeResponse(400, {
      'code': 'invalid_grade',
      'message': 'The grade does not fit the scheme.',
    });

    await expectLater(
      repository.approve(21, const StepApproveRequest(gradeValue: '11')),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'invalid_grade')),
    );
  });

  test('completing too early is refused with steps_not_approved', () async {
    answers['cases/9/complete/'] = const FakeResponse(409, {
      'code': 'steps_not_approved',
      'message': 'Every step must be approved.',
    });

    await expectLater(
      repository.complete(9),
      throwsA(
        isA<ApiError>().having((e) => e.code, 'code', 'steps_not_approved'),
      ),
    );
  });

  test('test_sv08_the_cases_to_confirm_come_from_their_own_list', () async {
    final cases = await repository.casesToComplete();

    expect(cases.single, caseToComplete());
    expect(cases.single.lastStepId, 21);
    expect(adapter.to('cases/to-complete/').single.method, 'GET');
  });

  test('test_sv16_an_x_ray_is_added_to_the_step', () async {
    final step = await repository.addXray(21, 902);

    expect(step.mediaIds, [80, 81, 902]);
    expect(adapter.to('steps/21/xrays/').single.data, {
      'media_ids': [902],
    });
  });
}
