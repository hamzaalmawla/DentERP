import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/supervisor/queue/model/diagnosis_queue.dart';
import 'package:spu_dental/features/supervisor/queue/viewmodel/diagnosis_queue_view_model.dart';
import 'package:spu_dental/features/supervisor/queue/viewmodel/eligible_students_view_model.dart';

import 'diagnosis_queue_fixtures.dart';

void main() {
  group('queue model', () {
    test('test_us10_only_waiting_entries_and_their_clinics_by_number', () {
      final queue = buildDiagnosisQueue(
        entries: [
          queueEntry(clinicId: 9),
          queueEntry(id: 2),
          queueEntry(id: 3, status: 'assigned'),
          queueEntry(id: 4, clinicId: 9),
        ],
        clinics: [
          clinic(id: 9, number: '10', name: 'عيادة التشخيص ٢'),
          clinic(),
          clinic(id: 5, number: '3', name: 'عيادة بلا مرضى'),
        ],
      );

      expect(queue.entries.map((e) => e.id), [1, 2, 4]);
      expect(queue.clinics.map((c) => (c.id, c.label, c.waiting)), [
        (4, '2 عيادة التشخيص', 1),
        (9, '10 عيادة التشخيص ٢', 2),
      ]);
    });

    test('the clinic filter keeps the server order', () {
      final queue = buildDiagnosisQueue(
        entries: [
          queueEntry(clinicId: 9),
          queueEntry(id: 2),
          queueEntry(id: 3, clinicId: 9),
        ],
        clinics: [clinic()],
      );

      expect(queue.withClinic(9).visible.map((e) => e.id), [1, 3]);
      expect(queue.withClinic(null).visible.map((e) => e.id), [1, 2, 3]);
      expect(queue.clinicOf(queue.entries.first)?.label, '#9');
    });

    test('a clinic filter with nobody waiting any more falls back to all', () {
      final queue = buildDiagnosisQueue(
        entries: [queueEntry()],
        clinics: [clinic()],
        clinicId: 9,
      );

      expect(queue.clinicId, isNull);
      expect(queue.withClinic(9).clinicId, isNull);
    });
  });

  group('queue view model', () {
    test('test_us10_loads_the_waiting_patients_of_my_clinics', () async {
      final repository = FakeDiagnosisQueueRepository();
      final container = diagnosisQueueContainer(repository);
      addTearDown(container.dispose);
      final sub = container.listen(diagnosisQueueViewModelProvider, (_, _) {});
      addTearDown(sub.close);

      final queue = await container.read(
        diagnosisQueueViewModelProvider.future,
      );

      expect(queue.entries.map((e) => e.patient.fullName), [
        'سامر الخطيب',
        'رنا سليمان',
      ]);
      expect(repository.queueLoads, 1);
    });

    test('test_us10_assign_sends_one_request_and_refreshes', () async {
      final repository = FakeDiagnosisQueueRepository()..gate = Completer();
      final container = diagnosisQueueContainer(repository);
      addTearDown(container.dispose);
      final sub = container.listen(diagnosisQueueViewModelProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(diagnosisQueueViewModelProvider.future);
      final viewModel = container.read(
        diagnosisQueueViewModelProvider.notifier,
      );

      final first = viewModel.assign(1, 7);
      expect(
        container.read(diagnosisQueueViewModelProvider).value?.assigningId,
        1,
      );
      // A second tap while the first runs sends nothing.
      expect(await viewModel.assign(1, 7), isNull);
      expect(await viewModel.assign(2, 8), isNull);
      repository.gate!.complete();

      expect(await first, isNull);
      expect(repository.assigned, [(1, 7)]);
      expect(repository.queueLoads, 2);
      final queue = container.read(diagnosisQueueViewModelProvider).value!;
      expect(queue.entries.map((e) => e.id), [2]);
      expect(queue.assigningId, isNull);
    });

    test(
      'the clinic filter survives the refresh after an assignment',
      () async {
        final repository = FakeDiagnosisQueueRepository(
          entries: [
            queueEntry(),
            queueEntry(id: 2, clinicId: 9),
            queueEntry(id: 3, clinicId: 9),
          ],
        );
        final container = diagnosisQueueContainer(repository);
        addTearDown(container.dispose);
        final sub = container.listen(
          diagnosisQueueViewModelProvider,
          (_, _) {},
        );
        addTearDown(sub.close);
        await container.read(diagnosisQueueViewModelProvider.future);
        final viewModel = container.read(
          diagnosisQueueViewModelProvider.notifier,
        )..selectClinic(9);

        await viewModel.assign(2, 7);

        final queue = container.read(diagnosisQueueViewModelProvider).value!;
        expect(queue.clinicId, 9);
        expect(queue.visible.map((e) => e.id), [3]);
      },
    );

    test(
      'test_us10_a_refused_student_keeps_the_queue_and_returns_the_error',
      () async {
        final repository = FakeDiagnosisQueueRepository()
          ..error = const ApiError(code: 'student_not_in_clinic')
          ..failing = 'assign';
        final container = diagnosisQueueContainer(repository);
        addTearDown(container.dispose);
        final sub = container.listen(
          diagnosisQueueViewModelProvider,
          (_, _) {},
        );
        addTearDown(sub.close);
        await container.read(diagnosisQueueViewModelProvider.future);

        final error = await container
            .read(diagnosisQueueViewModelProvider.notifier)
            .assign(1, 9);

        expect(error?.code, 'student_not_in_clinic');
        final queue = container.read(diagnosisQueueViewModelProvider).value!;
        expect(queue.entries.map((e) => e.id), [1, 2]);
        expect(queue.assigningId, isNull);
        expect(repository.queueLoads, 1);
      },
    );

    test('a patient no longer waiting reloads the queue', () async {
      final repository = FakeDiagnosisQueueRepository()
        ..error = const ApiError(code: queueEntryNotWaiting)
        ..failing = 'assign';
      final container = diagnosisQueueContainer(repository);
      addTearDown(container.dispose);
      final sub = container.listen(diagnosisQueueViewModelProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(diagnosisQueueViewModelProvider.future);
      repository.entries = [queueEntry(id: 2)];

      final error = await container
          .read(diagnosisQueueViewModelProvider.notifier)
          .assign(1, 7);

      expect(error?.code, queueEntryNotWaiting);
      expect(repository.queueLoads, 2);
      final queue = container.read(diagnosisQueueViewModelProvider).value!;
      expect(queue.entries.map((e) => e.id), [2]);
      expect(queue.assigningId, isNull);
    });

    test('a failed load is an error state, and refresh loads again', () async {
      final repository = FakeDiagnosisQueueRepository()
        ..error = const ApiError(code: ApiError.networkError)
        ..failing = 'queue';
      final container = diagnosisQueueContainer(repository);
      addTearDown(container.dispose);
      final sub = container.listen(diagnosisQueueViewModelProvider, (_, _) {});
      addTearDown(sub.close);

      await expectLater(
        container.read(diagnosisQueueViewModelProvider.future),
        throwsA(isA<ApiError>()),
      );
      repository.error = null;
      await container.read(diagnosisQueueViewModelProvider.notifier).refresh();

      expect(container.read(diagnosisQueueViewModelProvider).value, isNotNull);
    });
  });

  group('eligible students view model', () {
    test('test_us10_lists_the_clinic_students_and_searches', () async {
      final repository = FakeDiagnosisQueueRepository();
      final container = diagnosisQueueContainer(repository);
      addTearDown(container.dispose);
      final provider = eligibleStudentsViewModelProvider(4);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);

      final all = await container.read(provider.future);
      expect(all.students.map((s) => s.id), [7, 8]);

      await container.read(provider.notifier).search('  عمر ');
      final found = container.read(provider).value!;
      expect(found.search, 'عمر');
      expect(found.students.map((s) => s.id), [8]);
      expect(repository.searches, [(4, null), (4, 'عمر')]);
    });

    test('a failed search is an error state, and retry repeats it', () async {
      final repository = FakeDiagnosisQueueRepository();
      final container = diagnosisQueueContainer(repository);
      addTearDown(container.dispose);
      final provider = eligibleStudentsViewModelProvider(4);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
      await container.read(provider.future);
      repository
        ..error = const ApiError(code: ApiError.timeout)
        ..failing = 'students';

      await container.read(provider.notifier).search('Omar');
      expect(container.read(provider), isA<AsyncError<EligibleStudents>>());

      repository.error = null;
      await container.read(provider.notifier).retry();
      expect(container.read(provider).value?.students.map((s) => s.id), [8]);
      expect(repository.searches.last, (4, 'Omar'));
    });
  });
}
