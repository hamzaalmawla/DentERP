import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/supervisor/queue/model/diagnosis_queue_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../../core/api/fake_adapter.dart';
import 'diagnosis_queue_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late Map<String, FakeResponse> answers;
  late DiagnosisQueueRepository repository;

  setUp(() {
    events = AuthSessionEvents();
    answers = {
      'diagnosis-queue/': FakeResponse(200, [
        queueEntryJson(),
        queueEntryJson(id: 2, clinicId: 9),
      ]),
      'clinics/': FakeResponse(200, [clinicJson()]),
      'clinics/4/seatable-students/': FakeResponse(200, [
        studentJson(),
        studentJson(id: 9, inClinicCourse: false),
      ]),
      'diagnosis-queue/1/assign/': FakeResponse(
        200,
        queueEntryJson(status: 'assigned', studentId: 7),
      ),
      'diagnosis-queue/1/cancel/': FakeResponse(
        200,
        queueEntryJson(status: 'cancelled'),
      ),
    };
    adapter = FakeAdapter((options) async {
      final match =
          answers.entries.where((a) => options.path.endsWith(a.key)).toList()
            ..sort((a, b) => b.key.length.compareTo(a.key.length));
      return match.first.value;
    });
    repository = ApiDiagnosisQueueRepository(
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

  test('test_us10_queue_reads_get_diagnosis_queue_in_server_order', () async {
    final entries = await repository.queue();

    expect(entries.map((e) => (e.id, e.clinicId)), [(1, 4), (2, 9)]);
    expect(entries.first.patient.fullName, 'سامر الخطيب');
    final request = adapter.to('diagnosis-queue/').single;
    expect(request.method, 'GET');
    expect(request.queryParameters, isEmpty);
  });

  test('clinics reads GET clinics/ for the filter names', () async {
    final clinics = await repository.clinics();

    expect(clinics.single.number, '2');
    expect(adapter.to('clinics/').single.method, 'GET');
  });

  test(
    'test_us10_eligible_students_are_the_clinic_course_students_only',
    () async {
      final students = await repository.eligibleStudents(4);

      expect(students.map((s) => s.id), [7]);
      final request = adapter.to('clinics/4/seatable-students/').single;
      expect(request.method, 'GET');
      expect(request.queryParameters, isEmpty);
    },
  );

  test('a search sends q, and a blank one sends nothing', () async {
    await repository.eligibleStudents(4, search: '  ليلى ');
    await repository.eligibleStudents(4, search: '   ');

    final requests = adapter.to('clinics/4/seatable-students/');
    expect(requests.first.queryParameters, {'q': 'ليلى'});
    expect(requests.last.queryParameters, isEmpty);
  });

  test('test_us10_assign_posts_the_student_id', () async {
    final entry = await repository.assign(1, 7);

    expect(entry.status, QueueEntryStatus.assigned);
    expect(entry.assignedStudentId, 7);
    final request = adapter.to('diagnosis-queue/1/assign/').single;
    expect(request.method, 'POST');
    expect(request.data, {'student_id': 7});
  });

  test('test_db20_cancel_posts_the_reason', () async {
    final entry = await repository.cancel(1, 'غادر المريض');

    expect(entry.status, QueueEntryStatus.cancelled);
    final request = adapter.to('diagnosis-queue/1/cancel/').single;
    expect(request.method, 'POST');
    expect(request.data, {'reason': 'غادر المريض'});
  });

  test(
    'a refused assignment is thrown as the API error with its code',
    () async {
      answers['diagnosis-queue/1/assign/'] = const FakeResponse(400, {
        'code': 'student_not_in_clinic',
        'message':
            'The student is not enrolled this term in a course of this clinic.',
        'details': {'field': 'student_id'},
      });

      await expectLater(
        repository.assign(1, 9),
        throwsA(
          isA<ApiError>().having(
            (e) => e.code,
            'code',
            'student_not_in_clinic',
          ),
        ),
      );
    },
  );
}
