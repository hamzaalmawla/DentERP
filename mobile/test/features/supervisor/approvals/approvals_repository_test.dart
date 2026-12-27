import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/supervisor/approvals/model/approvals_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../../core/api/fake_adapter.dart';
import 'approvals_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late Map<String, FakeResponse> answers;
  late ApprovalsRepository repository;

  setUp(() {
    events = AuthSessionEvents();
    answers = {
      'approvals/': FakeResponse(200, [
        approvalJson(),
        approvalJson(id: 2, type: 'step'),
      ]),
      'diagnoses/to-refer/': FakeResponse(200, [toReferJson()]),
      'clinics/': FakeResponse(200, [clinicJson()]),
      'diagnoses/1/': FakeResponse(200, diagnosisJson()),
      'patients/51/': FakeResponse(200, patientRecordJson()),
      'media/70/': FakeResponse(200, mediaJson()),
      'diagnoses/1/approve/': FakeResponse(
        200,
        diagnosisJson(status: 'approved'),
      ),
      'diagnoses/1/xrays/': FakeResponse(200, diagnosisJson()),
      'diagnoses/1/return/': FakeResponse(
        200,
        diagnosisJson(status: 'returned', returnComment: 'أكمل القصة الطبية'),
      ),
    };
    adapter = FakeAdapter((options) async {
      final match =
          answers.entries.where((a) => options.path.endsWith(a.key)).toList()
            ..sort((a, b) => b.key.length.compareTo(a.key.length));
      return match.first.value;
    });
    repository = ApiApprovalsRepository(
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

  test('test_sv04_queue_reads_get_approvals_in_server_order', () async {
    final items = await repository.queue();

    expect(items.map((i) => (i.type, i.id)), [
      (ApprovalItemType.diagnosis, 1),
      (ApprovalItemType.step, 2),
    ]);
    final request = adapter.to('approvals/').single;
    expect(request.method, 'GET');
    expect(request.queryParameters, isEmpty);
  });

  test('test_sv05_the_diagnoses_to_refer_are_read', () async {
    final found = await repository.diagnosesToRefer();

    expect(found.map((d) => (d.id, d.itemsToRefer)), [(1, 2)]);
    expect(adapter.to('diagnoses/to-refer/').single.method, 'GET');
  });

  test('clinics reads GET clinics/ for the filter names', () async {
    final clinics = await repository.clinics();

    expect(clinics.single.number, '2');
    expect(adapter.to('clinics/').single.method, 'GET');
  });

  test('test_sv04_diagnosis_patient_and_xray_are_read', () async {
    final diagnosis = await repository.diagnosis(1);
    final patient = await repository.patient(diagnosis.patientId);
    final xray = await repository.media(diagnosis.xrayMediaIds.single);

    expect(diagnosis.status, DiagnosisStatus.submitted);
    expect(diagnosis.toothFindings.single.tooth, 36);
    expect(patient.patient.fullName, 'سامر الخطيب');
    expect(xray.url, 'https://storage.test/xray-70.jpg');
  });

  test('test_us13_approve_posts_to_the_approve_action', () async {
    final diagnosis = await repository.approve(1);

    expect(diagnosis.status, DiagnosisStatus.approved);
    final request = adapter.to('diagnoses/1/approve/').single;
    expect(request.method, 'POST');
  });

  test('test_us13_return_posts_the_comment', () async {
    final diagnosis = await repository.returnToStudent(1, 'أكمل القصة الطبية');

    expect(diagnosis.status, DiagnosisStatus.returned);
    final request = adapter.to('diagnoses/1/return/').single;
    expect(request.method, 'POST');
    expect(request.data, {'comment': 'أكمل القصة الطبية'});
  });

  test('a refused return is thrown as the API error with its code', () async {
    answers['diagnoses/1/return/'] = const FakeResponse(400, {
      'code': 'comment_required',
      'message': 'A comment is required.',
    });

    await expectLater(
      repository.returnToStudent(1, ' '),
      throwsA(
        isA<ApiError>().having((e) => e.code, 'code', 'comment_required'),
      ),
    );
  });

  test('own work is refused with own_work', () async {
    answers['diagnoses/1/approve/'] = const FakeResponse(403, {
      'code': 'own_work',
      'message': 'You cannot review your own work.',
    });

    await expectLater(
      repository.approve(1),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'own_work')),
    );
  });

  test('test_sv16_an_x_ray_is_added_to_the_diagnosis', () async {
    final diagnosis = await repository.addXray(1, 902);

    expect(diagnosis.id, 1);
    expect(adapter.to('diagnoses/1/xrays/').single.data, {
      'media_ids': [902],
    });
  });
}
