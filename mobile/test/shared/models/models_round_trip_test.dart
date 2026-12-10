import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/shared/models/models.dart';

import 'model_registry.dart';
import 'openapi_schema.dart';

void main() {
  final doc = SchemaDoc.load();

  group(
    'every model reads the example built from its schema and writes it back',
    () {
      for (final spec in modelSpecs) {
        test(spec.schema, () {
          final example = doc.example(spec.schema);
          expect(spec.wire(example), example);
        });
      }
    },
  );

  group('responses as the server sends them', () {
    test(
      'a nullable field reads null, an unknown enum value reads unknown',
      () {
        final step = CaseStep.fromJson({
          ...doc.example('Step'),
          'status': 'archived',
          'submitted_at': null,
          'grade_value': null,
        });
        expect(step.status, StepStatus.unknown);
        expect(step.submittedAt, isNull);
        expect(step.gradeValue, isNull);
      },
    );

    test('a role list keeps known roles and maps a new one to unknown', () {
      final login = LoginResponse.fromJson({
        'access': 'a',
        'refresh': 'r',
        'must_change_password': false,
        'roles': ['student', 'auditor'],
      });
      expect(login.roles, [Role.student, Role.unknown]);
    });

    test('a nullable oneOf enum reads null', () {
      final profile = Profile.fromJson({
        ...doc.example('Profile'),
        'active_role': null,
      });
      expect(profile.activeRole, isNull);
    });

    test('a date stays a date and a date-time keeps its time', () {
      final entry = ChairAssignment.fromJson(doc.example('ChairAssignment'));
      expect(entry.day, DateTime(2026, 12, 10));
      expect(entry.toJson()['day'], '2026-12-10');
      final notification = AppNotification.fromJson(
        doc.example('Notification'),
      );
      expect(notification.createdAt, DateTime.utc(2026, 12, 10, 8, 30));
    });

    test('the patient page reads its rows', () {
      final page = Paginated<PatientRow>.fromJson({
        'count': 1,
        'next': null,
        'previous': null,
        'results': [doc.example('PatientRow')],
      }, (row) => PatientRow.fromJson(row! as Map<String, dynamic>));
      expect(page.results.single.alerts, hasLength(1));
      expect(page.next, isNull);
    });

    test('the error body keeps its details', () {
      final error = ApiErrorBody.fromJson({
        'code': 'step_out_of_order',
        'message': 'Approve the earlier steps first.',
        'details': {'step': 2},
      });
      expect(error.code, 'step_out_of_order');
      expect(error.details['step'], 2);
    });
  });

  group('request bodies', () {
    test('a PATCH sends only the sections that are set', () {
      const patch = DraftUpdateRequest(
        chiefComplaint: 'Pain',
        toothFindings: [ToothFinding(tooth: 36, codeId: 2)],
      );
      expect(patch.toJson(), {
        'chief_complaint': 'Pain',
        'tooth_findings': [
          {'tooth': 36, 'code_id': 2},
        ],
      });
    });

    test('defaults from the schema are sent', () {
      expect(const CreateDiagnosisRequest(patientId: 5).toJson(), {
        'patient_id': 5,
        'revise': false,
      });
    });

    test('mark read by ids or all', () {
      expect(const MarkReadRequest(ids: [1, 2]).toJson(), {
        'ids': [1, 2],
      });
      expect(const MarkReadRequest(all: true).toJson(), {'all': true});
    });
  });
}
