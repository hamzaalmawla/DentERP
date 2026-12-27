import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/supervisor/home/model/supervisor_home.dart';
import 'package:spu_dental/features/supervisor/home/viewmodel/supervisor_home_view_model.dart';

import '../step_review/step_review_fixtures.dart' show caseToComplete;
import 'supervisor_home_fixtures.dart';

void main() {
  /// Waits until the home has loaded or failed.
  Future<AsyncValue<SupervisorHome>> settled(
    ProviderContainer container,
  ) async {
    final done = Completer<void>();
    final sub = container.listen(supervisorHomeViewModelProvider, (_, next) {
      if (!next.isLoading && !done.isCompleted) done.complete();
    }, fireImmediately: true);
    addTearDown(sub.close);
    await done.future;
    return container.read(supervisorHomeViewModelProvider);
  }

  test('starts loading', () {
    final container = supervisorHomeContainer(FakeSupervisorHomeRepository());
    addTearDown(container.dispose);

    expect(
      container.read(supervisorHomeViewModelProvider),
      isA<AsyncLoading<SupervisorHome>>(),
    );
  });

  test('test_sv02_counts_approvals_per_type', () async {
    final container = supervisorHomeContainer(
      FakeSupervisorHomeRepository(
        approvalItems: [
          approval(type: 'diagnosis'),
          approval(id: 2, type: 'diagnosis'),
          approval(id: 3),
          approval(id: 4),
          approval(id: 5),
          approval(id: 6, type: 'something_new'),
        ],
      ),
    );
    addTearDown(container.dispose);

    final home = (await settled(container)).requireValue;

    expect(home.diagnosesWaiting, 2);
    expect(home.stepsWaiting, 3);
    expect(home.approvalsWaiting, 5);
  });

  test('test_sv02_counts_new_referrals_and_waiting_patients', () async {
    final container = supervisorHomeContainer(
      FakeSupervisorHomeRepository(
        referrals: [
          referral(),
          referral(id: 2),
          referral(id: 3, status: 'accepted'),
        ],
        queue: [
          queueEntry(),
          queueEntry(id: 2, status: 'assigned'),
          queueEntry(id: 3),
        ],
      ),
    );
    addTearDown(container.dispose);

    final home = (await settled(container)).requireValue;

    expect(home.newReferrals, 2);
    expect(home.patientsWaiting, 2);
  });

  test(
    'test_sv02_groups_my_clinics_today_with_sessions_students_and_attendance',
    () async {
      final container = supervisorHomeContainer(
        FakeSupervisorHomeRepository(
          schedule: [
            entry(
              assignmentId: 1,
              clinicId: 9,
              clinicNumber: '10',
              present: true,
            ),
            entry(assignmentId: 2, studentId: 7, present: true),
            entry(assignmentId: 3, studentId: 8, present: false),
            entry(assignmentId: 4, sessionId: 2, studentId: 7),
            entry(assignmentId: 5, sessionId: 2, studentId: 9),
          ],
        ),
      );
      addTearDown(container.dispose);

      final clinics = (await settled(container)).requireValue.clinicsToday;

      expect(clinics.map((c) => c.clinicNumber), ['2', '10']);
      final endo = clinics.first;
      expect(endo.clinicId, 4);
      expect(endo.sessions, 2);
      expect(endo.students, 3);
      expect(endo.present, 1);
      expect(endo.absent, 1);
      expect(clinics.last.students, 1);
      expect(clinics.last.present, 1);
    },
  );

  test('test_sv02_empty_when_nothing_waits_and_no_clinic_today', () async {
    final container = supervisorHomeContainer(FakeSupervisorHomeRepository());
    addTearDown(container.dispose);

    final home = (await settled(container)).requireValue;

    expect(home.isEmpty, isTrue);
    expect(home.clinicsToday, isEmpty);
  });

  test('test_sv05_counts_the_diagnoses_to_refer', () async {
    final container = supervisorHomeContainer(
      FakeSupervisorHomeRepository(toReferItems: [toRefer(), toRefer(id: 2)]),
    );
    addTearDown(container.dispose);

    final home = (await settled(container)).requireValue;

    expect(home.toRefer, 2);
    expect(home.isEmpty, isFalse);
  });

  test('test_sv08_counts_the_cases_to_confirm', () async {
    final container = supervisorHomeContainer(
      FakeSupervisorHomeRepository(casesToConfirm: [caseToComplete()]),
    );
    addTearDown(container.dispose);

    final home = (await settled(container)).requireValue;

    expect(home.casesToComplete, 1);
    expect(home.isEmpty, isFalse);
  });

  test('test_sv02_not_empty_with_one_waiting_item', () async {
    final container = supervisorHomeContainer(
      FakeSupervisorHomeRepository(queue: [queueEntry()]),
    );
    addTearDown(container.dispose);

    expect((await settled(container)).requireValue.isEmpty, isFalse);
  });

  test(
    'test_sv02_one_failing_call_fails_the_home_with_its_api_error',
    () async {
      final repository = FakeSupervisorHomeRepository()
        ..error = const ApiError(code: 'permission_denied', message: 'no')
        ..failing = 'referrals';
      final container = supervisorHomeContainer(repository);
      addTearDown(container.dispose);

      final failed = await settled(container);

      expect(
        failed.error,
        isA<ApiError>().having((e) => e.code, 'code', 'permission_denied'),
      );
    },
  );

  test('test_sv02_error_is_kept_and_retry_loads_again', () async {
    final repository = FakeSupervisorHomeRepository(approvalItems: [approval()])
      ..error = const ApiError(code: ApiError.networkError, message: 'offline');
    final container = supervisorHomeContainer(repository);
    addTearDown(container.dispose);

    expect((await settled(container)).error, isA<ApiError>());

    repository.error = null;
    await container.read(supervisorHomeViewModelProvider.notifier).refresh();

    expect(
      container.read(supervisorHomeViewModelProvider).requireValue.stepsWaiting,
      1,
    );
    expect(repository.loads, 2);
  });

  test('test_sv02_refresh_while_still_failing_keeps_the_error', () async {
    final repository = FakeSupervisorHomeRepository()
      ..error = const ApiError(code: ApiError.networkError, message: 'offline');
    final container = supervisorHomeContainer(repository);
    addTearDown(container.dispose);
    await settled(container);

    await container.read(supervisorHomeViewModelProvider.notifier).refresh();

    expect(
      container.read(supervisorHomeViewModelProvider).error,
      isA<ApiError>(),
    );
  });
}
