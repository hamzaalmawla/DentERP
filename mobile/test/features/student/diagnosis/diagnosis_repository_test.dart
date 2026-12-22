import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/student/diagnosis/model/diagnosis_repository.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../../core/api/fake_adapter.dart';
import 'diagnosis_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late Map<String, FakeResponse> answers;
  late DiagnosisRepository repository;

  setUp(() {
    events = AuthSessionEvents();
    // By method and path.
    answers = {
      'POST diagnoses/': FakeResponse(201, diagnosisJson()),
      'GET diagnoses/12/': FakeResponse(200, diagnosisJson(filled: true)),
      'PATCH diagnoses/12/': FakeResponse(200, diagnosisJson(filled: true)),
      'POST diagnoses/12/submit/': FakeResponse(
        200,
        diagnosisJson(status: 'submitted', filled: true),
      ),
      'GET patients/51/': FakeResponse(200, patientRecordJson()),
      'GET media/70/': FakeResponse(200, mediaJson(70)),
    };
    adapter = FakeAdapter(
      (options) async => answers['${options.method} ${options.path}']!,
    );
    repository = ApiDiagnosisRepository(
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

  Matcher apiError(String code) =>
      throwsA(isA<ApiError>().having((e) => e.code, 'code', code));

  test('open starts the diagnosis of the patient', () async {
    final diagnosis = await repository.open(51);
    expect(diagnosis.id, 12);
    expect(adapter.requests.single.data, {'patient_id': 51, 'revise': false});
  });

  test(
    'open reads the diagnosis in progress the server names (BR-02)',
    () async {
      answers['POST diagnoses/'] = const FakeResponse(409, <String, Object?>{
        'code': 'diagnosis_in_progress',
        'message': '',
        'details': {'diagnosis_id': 12},
      });
      final diagnosis = await repository.open(51);
      expect(diagnosis.chiefComplaint, isNotEmpty);
      expect(adapter.requests.map((r) => r.method), ['POST', 'GET']);
    },
  );

  test('open throws any other refusal', () async {
    answers['POST diagnoses/'] = FakeResponse(
      400,
      errorBody('not_in_diagnosis_queue'),
    );
    await expectLater(repository.open(51), apiError('not_in_diagnosis_queue'));
  });

  test('save sends every section to PATCH diagnoses/{id}/', () async {
    await repository.save(12, completeForm().toRequest(wizardLookups));
    final request = adapter.requests.single;
    expect(request.method, 'PATCH');
    expect((request.data as Map).keys, {
      'chief_complaint',
      'medical_history',
      'tooth_findings',
      'soft_tissue_findings',
      'soft_tissue_notes',
      'index_scores',
      'xray_findings',
      'xray_media_ids',
      'diagnosis_text',
      'plan_items',
    });
  });

  test('submit sends the chosen supervisor', () async {
    final sent = await repository.submit(12, 3);
    expect(sent.status, DiagnosisStatus.submitted);
    expect(adapter.requests.single.path, 'diagnoses/12/submit/');
    expect(adapter.requests.single.data, {'supervisor_id': 3});
  });

  test('the patient and an X-ray are read by id', () async {
    expect((await repository.patient(51)).patient.id, 51);
    expect((await repository.media(70)).id, 70);
  });

  test('supervisors are read for the diagnosis', () async {
    answers['GET diagnoses/12/supervisors/'] = const FakeResponse(200, [
      {'id': 3, 'name_ar': 'د. ليلى حداد', 'name_en': 'Dr Layla Haddad'},
      {'id': 8, 'name_ar': 'د. عمر ناصر', 'name_en': ''},
    ]);
    expect(await repository.supervisors(12), const [
      DiagnosisSupervisor(
        id: 3,
        nameAr: 'د. ليلى حداد',
        nameEn: 'Dr Layla Haddad',
      ),
      DiagnosisSupervisor(id: 8, nameAr: 'د. عمر ناصر', nameEn: ''),
    ]);
  });

  test('a clinic without supervisors gives an empty list', () async {
    answers['GET diagnoses/12/supervisors/'] = const FakeResponse(200, []);
    expect(await repository.supervisors(12), isEmpty);
  });
}
