import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/supervisor/transfer/model/transfer_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/patients.dart';

import '../../../core/api/fake_adapter.dart';
import 'transfer_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late Map<String, FakeResponse> answers;
  late TransferRepository repository;

  setUp(() {
    events = AuthSessionEvents();
    answers = {
      'patients/': FakeResponse(200, {
        'count': 2,
        'next': null,
        'previous': null,
        'results': [
          patientRowJson(),
          patientRowJson(id: 52, name: 'رنا سليمان'),
        ],
      }),
      'patients/51/': FakeResponse(200, recordJson()),
      'clinics/': FakeResponse(200, [clinicJson()]),
      'clinics/4/seatable-students/': FakeResponse(200, [
        studentJson(),
        studentJson(id: 9, inClinicCourse: false),
      ]),
      'patients/51/transfer/': FakeResponse(200, transferJson()),
    };
    adapter = FakeAdapter((options) async {
      final match =
          answers.entries.where((a) => options.path.endsWith(a.key)).toList()
            ..sort((a, b) => b.key.length.compareTo(a.key.length));
      return match.first.value;
    });
    repository = ApiTransferRepository(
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

  test('patients reads the first page of GET patients/', () async {
    final patients = await repository.patients();

    expect(patients.map((p) => p.id), [51, 52]);
    final request = adapter.to('patients/').single;
    expect(request.method, 'GET');
    expect(request.queryParameters, isEmpty);
  });

  test(
    'a patient search sends search, and a blank one sends nothing',
    () async {
      await repository.patients(search: '  سامر ');
      await repository.patients(search: '  ');

      final requests = adapter.to('patients/');
      expect(requests.first.queryParameters, {'search': 'سامر'});
      expect(requests.last.queryParameters, isEmpty);
    },
  );

  test('test_us17_patient_reads_the_active_assignments', () async {
    final record = await repository.patient(51);

    expect(record.patient.fullName, 'سامر الخطيب');
    expect(record.assignments.map((a) => (a.studentId, a.purpose, a.caseId)), [
      (7, AssignmentPurpose.diagnosis, null),
      (7, AssignmentPurpose.treatment, 30),
    ]);
    expect(adapter.to('patients/51/').single.method, 'GET');
  });

  test('clinics reads GET clinics/', () async {
    final clinics = await repository.clinics();

    expect(clinics.single.id, 4);
    expect(adapter.to('clinics/').single.method, 'GET');
  });

  test(
    'students are the clinic course students only, searched with q',
    () async {
      final students = await repository.students(4);
      await repository.students(4, search: ' عمر ');

      expect(students.map((s) => s.id), [8]);
      final requests = adapter.to('clinics/4/seatable-students/');
      expect(requests.first.queryParameters, isEmpty);
      expect(requests.last.queryParameters, {'q': 'عمر'});
    },
  );

  test(
    'test_us17_transfer_posts_the_student_and_reason_without_from_student',
    () async {
      final transfer = await repository.transfer(
        51,
        const TransferRequest(toStudentId: 8, reason: 'الطالب في إجازة مرضية'),
      );

      expect(transfer.movedCaseIds, [30]);
      expect(transfer.at, DateTime.utc(2026, 12, 14, 10, 30));
      final request = adapter.to('patients/51/transfer/').single;
      expect(request.method, 'POST');
      expect(request.data, {
        'to_student_id': 8,
        'reason': 'الطالب في إجازة مرضية',
      });
    },
  );

  test('the old student is sent when given', () async {
    await repository.transfer(
      51,
      const TransferRequest(toStudentId: 8, reason: 'سبب', fromStudentId: 7),
    );

    expect(adapter.to('patients/51/transfer/').single.data, {
      'to_student_id': 8,
      'reason': 'سبب',
      'from_student_id': 7,
    });
  });

  test('a refused transfer is thrown as the API error with its code', () async {
    answers['patients/51/transfer/'] = const FakeResponse(400, {
      'code': 'student_not_in_scope',
      'message': 'The student is not in your courses or clinics this term.',
      'details': {'field': 'to_student_id'},
    });

    await expectLater(
      repository.transfer(
        51,
        const TransferRequest(toStudentId: 9, reason: 'سبب'),
      ),
      throwsA(
        isA<ApiError>().having((e) => e.code, 'code', 'student_not_in_scope'),
      ),
    );
  });
}
