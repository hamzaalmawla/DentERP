import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/student/cases/model/cases_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/workcards.dart';

import '../../../core/api/fake_adapter.dart';
import 'cases_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late CasesRepository repository;

  setUp(() {
    events = AuthSessionEvents();
    adapter = FakeAdapter((options) async {
      if (options.path.endsWith('cases/9/')) {
        return FakeResponse(200, caseJson());
      }
      if (options.path.endsWith('patients/51/')) {
        return FakeResponse(200, patientJson());
      }
      return FakeResponse(200, stepJson(status: 'submitted', media: [501]));
    });
    repository = ApiCasesRepository(
      ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: InMemoryTokenStore(
            const AuthTokens(access: 'a', refresh: 'r'),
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

  test('the case and its patient are read', () async {
    final detail = await repository.caseDetail(9);
    final patient = await repository.patient(detail.caseRecord.patientId);

    expect(detail.caseRecord.tooth, 36);
    expect(detail.steps.map((s) => s.status), [
      StepStatus.approved,
      StepStatus.pending,
    ]);
    expect(patient.alerts.single.details, 'بنسلين');
    expect(adapter.to('cases/9/').single.method, 'GET');
  });

  test('test_us06_submit_posts_the_note_and_the_media_ids', () async {
    final step = await repository.submitStep(
      21,
      const StepSubmitRequest(note: 'تم', mediaIds: [501]),
    );

    expect(step.status, StepStatus.submitted);
    final request = adapter.to('steps/21/submit/').single;
    expect(request.method, 'POST');
    expect(request.data, {
      'note': 'تم',
      'media_ids': [501],
    });
  });

  test('a refusal is thrown as the API error with its code', () async {
    adapter.handler = (_) async =>
        FakeResponse(400, errorBody('step_out_of_order'));

    await expectLater(
      repository.submitStep(21, const StepSubmitRequest()),
      throwsA(
        isA<ApiError>().having((e) => e.code, 'code', 'step_out_of_order'),
      ),
    );
  });
}
