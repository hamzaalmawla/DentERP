import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/supervisor/clinic_today/viewmodel/clinic_day_view_model.dart';
import 'package:spu_dental/features/supervisor/clinic_today/viewmodel/clinic_today_view_model.dart';

import 'clinic_today_fixtures.dart';

void main() {
  group('clinic and day choice', () {
    test('loads the grid clinics with today and no clinic chosen', () async {
      final container = clinicTodayContainer(FakeClinicTodayRepository());
      addTearDown(container.dispose);

      final choice = await container.read(clinicTodayViewModelProvider.future);

      expect(choice.clinics.map((c) => c.id), [4, 9]);
      expect(choice.clinicId, isNull);
      expect(choice.day, testDay);
      expect(choice.isToday, isTrue);
    });

    test('a supervisor with one clinic gets it chosen', () async {
      final container = clinicTodayContainer(
        FakeClinicTodayRepository(clinics: [clinic()]),
      );
      addTearDown(container.dispose);

      final choice = await container.read(clinicTodayViewModelProvider.future);

      expect(choice.clinicId, 4);
    });

    test('choosing a clinic and moving the day', () async {
      final container = clinicTodayContainer(FakeClinicTodayRepository());
      addTearDown(container.dispose);
      await container.read(clinicTodayViewModelProvider.future);
      final viewModel = container.read(clinicTodayViewModelProvider.notifier);

      viewModel
        ..selectClinic(9)
        ..selectClinic(3) // a lab: not offered, ignored
        ..shiftDay(-1);
      var choice = container.read(clinicTodayViewModelProvider).value!;
      expect(choice.clinicId, 9);
      expect(choice.day, DateTime(2026, 12, 13));
      expect(choice.isToday, isFalse);

      viewModel.selectDay(DateTime(2026, 12, 31, 15, 30));
      choice = container.read(clinicTodayViewModelProvider).value!;
      expect(choice.day, DateTime(2026, 12, 31));
    });

    test('a failure is the state and refresh retries', () async {
      final repository = FakeClinicTodayRepository()
        ..error = const ApiError(code: 'network_error');
      final container = clinicTodayContainer(repository);
      addTearDown(container.dispose);
      final sub = container.listen(clinicTodayViewModelProvider, (_, _) {});
      addTearDown(sub.close);

      await expectLater(
        container.read(clinicTodayViewModelProvider.future),
        throwsA(isA<ApiError>()),
      );
      repository.error = null;
      await container.read(clinicTodayViewModelProvider.notifier).refresh();

      expect(
        container.read(clinicTodayViewModelProvider).value?.clinics,
        hasLength(2),
      );
    });
  });

  group('the grid of a day', () {
    final key = (clinicId: 4, day: testDay);

    Future<(ProviderContainer, FakeClinicTodayRepository)> load({
      FakeClinicTodayRepository? repository,
      DateTime? day,
    }) async {
      final repo = repository ?? FakeClinicTodayRepository();
      final container = clinicTodayContainer(repo);
      addTearDown(container.dispose);
      final k = (clinicId: 4, day: day ?? testDay);
      final sub = container.listen(clinicDayViewModelProvider(k), (_, _) {});
      addTearDown(sub.close);
      await container.read(clinicDayViewModelProvider(k).future);
      return (container, repo);
    }

    ClinicDayState stateOf(ProviderContainer c, [DateTime? day]) => c
        .read(clinicDayViewModelProvider((clinicId: 4, day: day ?? testDay)))
        .value!;

    ClinicDayViewModel viewModelOf(ProviderContainer c, [DateTime? day]) =>
        c.read(
          clinicDayViewModelProvider((clinicId: 4, day: day ?? testDay))
              .notifier,
        );

    test(
      'test_us21_loads_the_saved_distribution_of_the_clinic_and_day',
      () async {
        final (container, repository) = await load();

        final state = stateOf(container);
        expect(repository.dayLoads, [(4, testDay)]);
        expect(state.grid.assignmentIds, {100, 101, 102, 103, 104});
        expect(state.presentOf(state.grid.student(101)!), isTrue);
        expect(state.presentOf(state.grid.student(100)!), isNull);
        expect(state.canMark, isTrue);
        expect(state.canMove, isTrue);
      },
    );

    test(
      'marks are a draft until saved; marking the saved value clears it',
      () async {
        final (container, repository) = await load();
        final viewModel = viewModelOf(container);

        viewModel
          ..mark(100, false)
          ..mark(101, true) // already present on the server
          ..mark(999, true); // not in the grid
        expect(stateOf(container).marks, {100: false});
        viewModel.mark(101, false);
        viewModel.mark(101, true);
        expect(stateOf(container).marks, {100: false});
        expect(repository.attendanceRequests, isEmpty);
      },
    );

    test('test_us21_bulk_attendance_sends_one_request', () async {
      final (container, repository) = await load();
      final viewModel = viewModelOf(container);

      viewModel.markSession(1);
      viewModel.mark(102, false);
      expect(stateOf(container).marks, {100: true, 102: false, 103: true});

      final error = await viewModel.save();

      expect(error, isNull);
      expect(repository.attendanceRequests, hasLength(1));
      expect(
        repository.attendanceRequests.single.map(
          (m) => (m.assignmentId, m.present),
        ),
        [(100, true), (102, false), (103, true)],
      );
      final state = stateOf(container);
      expect(state.marks, isEmpty);
      expect(state.grid.student(100)?.present, isTrue);
      expect(state.grid.student(102)?.present, isFalse);
      expect(state.grid.student(104)?.present, isNull);
    });

    test('saving with no change sends nothing; a second save waits', () async {
      final (container, repository) = await load();
      final viewModel = viewModelOf(container);

      expect(await viewModel.save(), isNull);
      expect(repository.attendanceRequests, isEmpty);

      repository.gate = Completer<void>();
      viewModel.mark(100, true);
      final first = viewModel.save();
      expect(stateOf(container).saving, isTrue);
      viewModel.mark(102, true); // ignored while saving
      expect(await viewModel.save(), isNull);
      repository.gate!.complete();
      await first;

      expect(repository.attendanceRequests, hasLength(1));
      expect(stateOf(container).marks, isEmpty);
    });

    test('a refused save keeps the marks and answers the error', () async {
      final (container, repository) = await load();
      final viewModel = viewModelOf(container);
      repository
        ..error = const ApiError(code: 'network_error')
        ..failing = 'attendance';

      viewModel.mark(100, true);
      final error = await viewModel.save();

      expect(error?.code, 'network_error');
      final state = stateOf(container);
      expect(state.saving, isFalse);
      expect(state.marks, {100: true});
    });

    test('test_us21_attendance_on_a_future_day_is_disabled', () async {
      final tomorrow = DateTime(2026, 12, 15);
      final (container, repository) = await load(day: tomorrow);
      final viewModel = viewModelOf(container, tomorrow);

      viewModel
        ..mark(100, true)
        ..markSession(1);

      expect(stateOf(container, tomorrow).canMark, isFalse);
      expect(stateOf(container, tomorrow).marks, isEmpty);
      expect(await viewModel.save(), isNull);
      expect(repository.attendanceRequests, isEmpty);
    });

    test('test_us21_move_a_student_to_another_chair_for_the_session', () async {
      final (container, repository) = await load();
      final viewModel = viewModelOf(container);
      viewModel.mark(104, true);

      final error = await viewModel.move(104, 12);

      expect(error, isNull);
      expect(repository.moves, [(104, 12)]);
      expect(repository.dayLoads, hasLength(2));
      final state = stateOf(container);
      expect(state.grid.slotOf(104)?.chairId, 12);
      expect(state.moving, isNull);
      // The unsaved mark of the moved student is kept.
      expect(state.marks, {104: true});
    });

    test('test_us21_out_of_service_and_blocked_chairs_are_not_sent', () async {
      final (container, repository) = await load();
      final viewModel = viewModelOf(container);

      expect((await viewModel.move(102, 13))?.code, 'chair_out_of_service');
      expect((await viewModel.move(102, 11))?.code, 'chair_taken');
      expect((await viewModel.move(103, 11))?.code, 'chair_full');
      expect((await viewModel.move(103, 99))?.code, 'chair_not_in_clinic');
      expect(repository.moves, isEmpty);
    });

    test('a move on a past day is not sent', () async {
      final yesterday = DateTime(2026, 12, 13);
      final (container, repository) = await load(day: yesterday);

      final error = await viewModelOf(container, yesterday).move(104, 12);

      expect(error?.code, 'day_in_past');
      expect(stateOf(container, yesterday).canMove, isFalse);
      expect(repository.moves, isEmpty);
    });

    test('a chair taken meanwhile reloads the grid', () async {
      final (container, repository) = await load();
      repository
        ..error = const ApiError(code: 'chair_taken', statusCode: 409)
        ..failing = 'move';

      final error = await viewModelOf(container).move(104, 12);

      expect(error?.code, 'chair_taken');
      expect(repository.dayLoads, hasLength(2));
      expect(stateOf(container).moving, isNull);
    });

    test('another failure of a move does not reload', () async {
      final (container, repository) = await load();
      repository
        ..error = const ApiError(code: 'network_error')
        ..failing = 'move';

      final error = await viewModelOf(container).move(104, 12);

      expect(error?.code, 'network_error');
      expect(repository.dayLoads, hasLength(1));
      expect(stateOf(container).moving, isNull);
    });

    test('a clinic outside my scope is the error of the state', () async {
      final repository = FakeClinicTodayRepository()
        ..error = const ApiError(code: 'not_found', statusCode: 404);
      final container = clinicTodayContainer(repository);
      addTearDown(container.dispose);
      final sub = container.listen(clinicDayViewModelProvider(key), (_, _) {});
      addTearDown(sub.close);

      await expectLater(
        container.read(clinicDayViewModelProvider(key).future),
        throwsA(isA<ApiError>().having((e) => e.code, 'code', 'not_found')),
      );
    });
  });
}
