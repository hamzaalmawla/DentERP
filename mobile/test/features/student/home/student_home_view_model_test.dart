import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/student/home/model/student_home.dart';
import 'package:spu_dental/features/student/home/viewmodel/student_home_view_model.dart';

import 'student_home_fixtures.dart';

void main() {
  /// Waits until the home has loaded or failed.
  Future<AsyncValue<StudentHome>> settled(ProviderContainer container) async {
    final done = Completer<void>();
    final sub = container.listen(studentHomeViewModelProvider, (_, next) {
      if (!next.isLoading && !done.isCompleted) done.complete();
    }, fireImmediately: true);
    addTearDown(sub.close);
    await done.future;
    return container.read(studentHomeViewModelProvider);
  }

  ProviderContainer containerOf(FakeStudentHomeRepository repository) {
    final container = studentHomeContainer(repository);
    addTearDown(container.dispose);
    return container;
  }

  test('test_st02_starts_loading', () {
    final container = containerOf(FakeStudentHomeRepository());

    expect(
      container.read(studentHomeViewModelProvider),
      isA<AsyncLoading<StudentHome>>(),
    );
  });

  test('test_st02_data_today_returned_waiting_and_notifications', () async {
    final repository = FakeStudentHomeRepository(
      schedule: [
        entry(),
        entry(assignmentId: 2, day: '2026-12-15'),
      ],
      cards: [
        card(
          cases: [
            caseJson(
              id: 21,
              steps: [
                stepJson(id: 2, status: 'returned'),
                stepJson(id: 3, order: 2, status: 'submitted'),
              ],
            ),
          ],
        ),
      ],
      notifications: [notification(), diagnosisReturned()],
      diagnoses: {1: diagnosis()},
      patients: {
        30: patient(id: 30, name: 'ليلى'),
        51: patient(),
      },
    );

    final home = (await settled(containerOf(repository))).requireValue;

    expect(home.today.map((e) => e.assignmentId), [1]);
    expect(home.returned.map((i) => '${i.kind.name}:${i.id}'), [
      'diagnosis:1',
      'step:2',
    ]);
    expect(home.returned.map((i) => i.patientName), ['سامر الخطيب', 'ليلى']);
    expect(home.waiting.single.id, 3);
    expect(home.notifications.map((n) => n.id), [1, 9]);
    expect(home.unreadCount, 2);
  });

  test('test_st02_empty', () async {
    final home = (await settled(containerOf(FakeStudentHomeRepository())))
        .requireValue;

    expect(home.isEmpty, isTrue);
  });

  test('test_st02_a_diagnosis_no_longer_mine_is_left_out', () async {
    // Transferred to another student: GET /diagnoses/{id}/ answers not_found.
    final repository = FakeStudentHomeRepository(
      notifications: [diagnosisReturned(diagnosisId: 6)],
    );

    final state = await settled(containerOf(repository));

    expect(state.requireValue.returned, isEmpty);
    expect(repository.calls, contains('diagnosis:6'));
  });

  test('test_st02_a_missing_patient_name_does_not_fail_the_home', () async {
    final repository = FakeStudentHomeRepository(
      notifications: [diagnosisReturned()],
      diagnoses: {1: diagnosis()},
    );

    final home = (await settled(containerOf(repository))).requireValue;

    expect(home.returned.single.patientName, '');
  });

  for (final failing in [
    'schedule',
    'workcards',
    'notifications',
    'diagnosis',
  ]) {
    test('test_st02_error_when_$failing fails', () async {
      final repository =
          FakeStudentHomeRepository(
              notifications: [diagnosisReturned()],
              diagnoses: {1: diagnosis()},
            )
            ..error = const ApiError(code: 'network_error', message: 'offline')
            ..failing = failing;

      final state = await settled(containerOf(repository));

      expect(state.hasError, isTrue);
      expect((state.error! as ApiError).code, 'network_error');
    });
  }

  test('test_st02_refresh_after_error_loads_again', () async {
    final repository = FakeStudentHomeRepository(schedule: [entry()])
      ..error = const ApiError(code: 'server_error', message: '');
    final container = containerOf(repository);
    expect((await settled(container)).hasError, isTrue);

    repository.error = null;
    await container.read(studentHomeViewModelProvider.notifier).refresh();

    final state = container.read(studentHomeViewModelProvider);
    expect(state.requireValue.today, hasLength(1));
    expect(repository.loads, 2);
  });
}
