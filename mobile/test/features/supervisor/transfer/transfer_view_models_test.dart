import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/supervisor/transfer/model/patient_transfer.dart';
import 'package:spu_dental/features/supervisor/transfer/viewmodel/patient_transfer_view_model.dart';
import 'package:spu_dental/features/supervisor/transfer/viewmodel/transfer_patients_view_model.dart';
import 'package:spu_dental/features/supervisor/transfer/viewmodel/transfer_students_view_model.dart';

import 'transfer_fixtures.dart';

void main() {
  /// Two students have the patient: 7 for a diagnosis and case 30, 5 for case 31.
  FakeTransferRepository twoStudents() => FakeTransferRepository(
    patientRecord: record(
      assignments: [
        assignmentJson(purpose: 'diagnosis', caseId: null),
        assignmentJson(id: 2),
        assignmentJson(id: 3, studentId: 5, caseId: 31),
      ],
    ),
  );

  group('form model', () {
    test('test_p1_17_current_students_carry_their_names_from_the_record', () {
      final form = buildTransferForm(
        record: record(
          assignments: [
            assignmentJson(purpose: 'diagnosis', caseId: null),
            assignmentJson(id: 2, nameAr: 'هبة سليمان', nameEn: 'Hiba Sleiman'),
            assignmentJson(id: 3, studentId: 5, caseId: 31),
          ],
        ),
        clinics: [clinic()],
      );

      expect(form.current.map((s) => (s.studentId, s.nameAr, s.nameEn)), [
        (5, '', ''),
        (7, 'هبة سليمان', 'Hiba Sleiman'),
      ]);
    });

    test('current students are grouped by student with their cases', () {
      final form = buildTransferForm(
        record: record(
          assignments: [
            assignmentJson(id: 3, studentId: 5, caseId: 31),
            assignmentJson(purpose: 'diagnosis', caseId: null),
            assignmentJson(id: 2),
          ],
        ),
        clinics: [clinic()],
      );

      expect(
        form.current.map(
          (s) => (s.studentId, s.diagnosis, s.caseIds.join(',')),
        ),
        [(5, false, '31'), (7, true, '30')],
      );
      expect(form.needsFromStudent, isTrue);
      expect(form.effectiveFromStudentId, isNull);
    });

    test('lab clinics are left out and the rest come by number', () {
      final form = buildTransferForm(
        record: record(),
        clinics: [
          clinic(id: 9, number: '10'),
          clinic(id: 3, number: '1', type: 'lab'),
          clinic(),
        ],
      );

      expect(form.clinics.map((c) => c.id), [4, 9]);
    });

    test('with one student, that student gives the patient up', () {
      final form = buildTransferForm(record: record(), clinics: const []);

      expect(form.needsFromStudent, isFalse);
      expect(form.effectiveFromStudentId, 7);
      expect(form.movingCaseIds, [30]);
    });
  });

  group('transfer', () {
    late FakeTransferRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = FakeTransferRepository();
      container = transferContainer(repository);
    });

    tearDown(() => container.dispose());

    PatientTransferViewModel viewModel() =>
        container.read(patientTransferViewModelProvider(51).notifier);

    Future<PatientTransferForm> load() =>
        container.read(patientTransferViewModelProvider(51).future);

    PatientTransferForm form() =>
        container.read(patientTransferViewModelProvider(51)).requireValue;

    Future<void> ready() async {
      container.listen(patientTransferViewModelProvider(51), (_, _) {});
      await load();
      viewModel()
        ..selectClinic(4)
        ..selectStudent(student());
    }

    test('test_us17_reason_required_sends_nothing', () async {
      await ready();

      for (final blank in ['', '   ', '\n\t ']) {
        final error = await viewModel().submit(blank);
        expect(error?.code, reasonRequired);
      }
      expect(viewModel().check(' '), isA<ApiError>());
      expect(repository.transfers, isEmpty);
      expect(form().done, isNull);
    });

    test('a reason over 500 characters is refused here', () async {
      await ready();

      final error = await viewModel().submit('a' * 501);

      expect(error?.code, reasonTooLong);
      expect(repository.transfers, isEmpty);
    });

    test(
      'test_us17_transfer_sends_one_request_with_the_new_student_and_reason',
      () async {
        await ready();

        final error = await viewModel().submit('  الطالب   في إجازة  ');

        expect(error, isNull);
        expect(repository.transfers, hasLength(1));
        final (patientId, request) = repository.transfers.single;
        expect(patientId, 51);
        expect(request.toStudentId, 8);
        expect(request.reason, 'الطالب في إجازة');
        // One student has the patient: the API does not need the old one.
        expect(request.fromStudentId, isNull);
        final done = form().done!;
        expect(done.movedCaseIds, [30]);
        expect(done.at, DateTime.utc(2026, 12, 14, 10, 30));
        expect(form().canSubmit, isFalse);
      },
    );

    test('the new student is required, and cannot be the old one', () async {
      container.listen(patientTransferViewModelProvider(51), (_, _) {});
      await load();

      expect((await viewModel().submit('سبب'))?.code, notAStudent);
      expect(form().canSubmit, isFalse);

      viewModel().selectStudent(
        student(id: 7, nameAr: 'ليلى حداد', nameEn: 'Layla Haddad'),
      );
      expect(form().canSubmit, isFalse);
      expect((await viewModel().submit('سبب'))?.code, sameStudent);
      expect(repository.transfers, isEmpty);
    });

    test(
      'test_us17_several_students_need_the_old_one_chosen_and_send_it',
      () async {
        repository = twoStudents();
        container.dispose();
        container = transferContainer(repository);
        await ready();

        expect(form().canSubmit, isFalse);
        expect((await viewModel().submit('سبب'))?.code, fromStudentRequired);
        expect(repository.transfers, isEmpty);

        viewModel()
          ..selectFromStudent(99) // not one of the patient's students
          ..selectFromStudent(5);
        expect(form().effectiveFromStudentId, 5);
        expect(form().movingCaseIds, [31]);
        expect(form().canSubmit, isTrue);

        expect(await viewModel().submit('سبب'), isNull);
        expect(repository.transfers.single.$2.fromStudentId, 5);
      },
    );

    test('a second submit while one runs sends nothing', () async {
      await ready();
      repository.gate = Completer<void>();

      final first = viewModel().submit('سبب');
      expect(form().submitting, isTrue);
      expect(form().canSubmit, isFalse);
      expect(await viewModel().submit('سبب'), isNull);
      repository.gate!.complete();
      expect(await first, isNull);

      expect(repository.transfers, hasLength(1));
      expect(await viewModel().submit('سبب'), isNull);
      expect(repository.transfers, hasLength(1));
    });

    test(
      'a refused transfer returns the error and keeps the choices',
      () async {
        await ready();
        repository
          ..error = const ApiError(code: 'student_not_in_scope')
          ..failing = 'transfer';

        final error = await viewModel().submit('سبب');

        expect(error?.code, 'student_not_in_scope');
        expect(form().submitting, isFalse);
        expect(form().toStudent?.id, 8);
        expect(form().done, isNull);
        expect(repository.recordLoads, 1);
      },
    );

    test(
      'when the patient\'s students changed, the patient is loaded again',
      () async {
        await ready();
        repository
          ..error = const ApiError(code: fromStudentRequired)
          ..failing = 'transfer';

        final error = await viewModel().submit('سبب');

        expect(error?.code, fromStudentRequired);
        expect(repository.recordLoads, 2);
        // The reload keeps the clinic chosen.
        expect(form().clinicId, 4);
      },
    );

    test('a patient no student has cannot be transferred', () async {
      repository = FakeTransferRepository(
        patientRecord: record(assignments: const []),
      );
      container.dispose();
      container = transferContainer(repository);
      await ready();

      expect(form().current, isEmpty);
      expect(form().canSubmit, isFalse);
      expect((await viewModel().submit('سبب'))?.code, noActiveAssignment);
      expect(repository.transfers, isEmpty);
    });

    test('a failed load is shown as the API error', () async {
      repository
        ..error = const ApiError(code: 'not_found', statusCode: 404)
        ..failing = 'patient';
      container.listen(patientTransferViewModelProvider(51), (_, _) {});

      await expectLater(load(), throwsA(isA<ApiError>()));
      expect(
        container.read(patientTransferViewModelProvider(51)).error,
        isA<ApiError>().having((e) => e.code, 'code', 'not_found'),
      );
    });

    test('a clinic that is not offered is not chosen', () async {
      container.listen(patientTransferViewModelProvider(51), (_, _) {});
      await load();

      viewModel().selectClinic(3); // the lab
      expect(form().clinicId, isNull);
      viewModel().selectClinic(9);
      expect(form().clinicId, 9);
    });
  });

  group('patient search', () {
    test('lists my patients, and a search asks the server again', () async {
      final repository = FakeTransferRepository();
      final container = transferContainer(repository);
      addTearDown(container.dispose);
      container.listen(transferPatientsViewModelProvider, (_, _) {});

      final first = await container.read(
        transferPatientsViewModelProvider.future,
      );
      expect(first.patients.map((p) => p.id), [51, 52]);

      await container
          .read(transferPatientsViewModelProvider.notifier)
          .search('  رنا ');
      final found = container.read(transferPatientsViewModelProvider).value!;
      expect(found.patients.map((p) => p.id), [52]);
      expect(found.search, 'رنا');
      expect(repository.patientSearches, [null, 'رنا']);
    });
  });

  group('students', () {
    test('lists the clinic students and searches them', () async {
      final repository = FakeTransferRepository();
      final container = transferContainer(repository);
      addTearDown(container.dispose);
      final provider = transferStudentsViewModelProvider(4);
      container.listen(provider, (_, _) {});

      final first = await container.read(provider.future);
      expect(first.students.map((s) => s.id), [7, 8]);

      await container.read(provider.notifier).search('Omar');
      expect(container.read(provider).value!.students.map((s) => s.id), [8]);
      expect(repository.studentSearches, [(4, null), (4, 'Omar')]);
    });

    test('a failed search shows its error and retry loads it again', () async {
      final repository = FakeTransferRepository()
        ..error = const ApiError(code: 'not_found', statusCode: 404)
        ..failing = 'students';
      final container = transferContainer(repository);
      addTearDown(container.dispose);
      final provider = transferStudentsViewModelProvider(4);
      container.listen(provider, (_, _) {});

      await expectLater(container.read(provider.future), throwsA(anything));
      expect(container.read(provider).hasError, isTrue);

      repository.error = null;
      await container.read(provider.notifier).retry();
      expect(container.read(provider).value!.students, hasLength(2));
    });
  });
}
