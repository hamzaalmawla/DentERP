import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/supervisor/chairs_now/model/chair_board.dart';
import 'package:spu_dental/features/supervisor/chairs_now/viewmodel/chair_board_view_model.dart';
import 'package:spu_dental/features/supervisor/chairs_now/viewmodel/chairs_now_view_model.dart';
import 'package:spu_dental/features/supervisor/chairs_now/viewmodel/seat_students_view_model.dart';

import 'chairs_now_fixtures.dart';

void main() {
  group('clinic choice', () {
    test(
      'loads the diagnosis and treatment clinics, the first one chosen',
      () async {
        final container = chairsNowContainer(FakeChairsNowRepository());
        addTearDown(container.dispose);

        final choice = await container.read(chairsNowViewModelProvider.future);

        expect(choice.clinics.map((c) => c.id), [4, 9]);
        expect(choice.clinicId, 4);
      },
    );

    test('a supervisor with one clinic gets it chosen', () async {
      final container = chairsNowContainer(
        FakeChairsNowRepository(clinics: [clinic()]),
      );
      addTearDown(container.dispose);

      final choice = await container.read(chairsNowViewModelProvider.future);

      expect(choice.clinicId, 4);
    });

    test('choosing a clinic ignores one not offered', () async {
      final container = chairsNowContainer(FakeChairsNowRepository());
      addTearDown(container.dispose);
      await container.read(chairsNowViewModelProvider.future);
      final viewModel = container.read(chairsNowViewModelProvider.notifier);

      viewModel
        ..selectClinic(9)
        ..selectClinic(3); // a lab
      expect(container.read(chairsNowViewModelProvider).value!.clinicId, 9);

      await viewModel.refresh();
      expect(container.read(chairsNowViewModelProvider).value!.clinicId, 9);
    });
  });

  group('chair table', () {
    Future<(ProviderContainer, ChairBoardViewModel)> open(
      FakeChairsNowRepository repository,
    ) async {
      final container = chairsNowContainer(repository);
      addTearDown(container.dispose);
      final sub = container.listen(chairBoardViewModelProvider(4), (_, _) {});
      addTearDown(sub.close);
      await container.read(chairBoardViewModelProvider(4).future);
      return (
        container,
        container.read(chairBoardViewModelProvider(4).notifier),
      );
    }

    ChairBoardState stateOf(ProviderContainer container) =>
        container.read(chairBoardViewModelProvider(4)).value!;

    test('loads the table with the time it was loaded', () async {
      final repository = FakeChairsNowRepository();
      final (container, _) = await open(repository);

      final state = stateOf(container);
      expect(repository.nowLoads, [4]);
      expect(state.board.chairs, hasLength(4));
      expect(state.updatedAt, testNow);
      expect(state.refreshFailed, isFalse);
    });

    test('a failed refresh keeps the table and says so', () async {
      final repository = FakeChairsNowRepository();
      final (container, viewModel) = await open(repository);

      repository.error = const ApiError(code: 'network_error');
      await viewModel.refresh();
      expect(stateOf(container).refreshFailed, isTrue);
      expect(stateOf(container).board.chairs, hasLength(4));

      repository.error = null;
      await viewModel.refresh();
      expect(stateOf(container).refreshFailed, isFalse);
    });

    test('test_us26_seat_calls_the_api_once_and_refreshes', () async {
      final repository = FakeChairsNowRepository()
        ..afterSeat = clinicNow(
          chairs: [
            chairNowJson(
              state: 'busy',
              students: [boardStudentJson(id: 20)],
              seatedAt: seatedAtJson,
            ),
          ],
        );
      final (container, viewModel) = await open(repository);

      final error = await viewModel.seat(11, [20, 21]);

      expect(error, isNull);
      expect(repository.seats.single.$1, 11);
      expect(repository.seats.single.$2, [20, 21]);
      expect(repository.nowLoads, [4, 4]);
      final chair = stateOf(container).board.chair(11)!;
      expect(stateOf(container).board.shownOf(chair), ChairShown.busy);
      expect(stateOf(container).working, isNull);
    });

    test('test_us26_one_to_three_students_enforced', () async {
      final repository = FakeChairsNowRepository();
      final (_, viewModel) = await open(repository);

      expect((await viewModel.seat(11, []))?.code, 'students_count');
      expect(
        (await viewModel.seat(11, [20, 21, 22, 23]))?.code,
        'students_count',
      );
      expect(repository.seats, isEmpty);
    });

    test('test_us26_only_free_chairs_are_sent', () async {
      final repository = FakeChairsNowRepository();
      final (_, viewModel) = await open(repository);

      expect((await viewModel.seat(12, [20]))?.code, 'chair_busy');
      expect((await viewModel.seat(13, [20]))?.code, 'chair_out_of_service');
      expect(repository.seats, isEmpty);
    });

    test('no seat while the clinic is closed', () async {
      final repository = FakeChairsNowRepository(now: clinicNow(closed: true));
      final (_, viewModel) = await open(repository);

      expect((await viewModel.seat(11, [20]))?.code, 'no_session_now');
      expect(repository.seats, isEmpty);
    });

    for (final code in [
      'chair_busy',
      'no_session_now',
      'student_already_seated',
    ]) {
      test('test_us26_${code}_is_returned_and_reloads', () async {
        final repository = FakeChairsNowRepository()
          ..failing = 'seat'
          ..error = ApiError(code: code, statusCode: 409)
          ..afterSeat = clinicNowFreed();
        final (container, viewModel) = await open(repository);

        final error = await viewModel.seat(11, [20]);

        expect(error?.code, code);
        expect(repository.seats, hasLength(1));
        expect(repository.nowLoads, [4, 4]);
        expect(stateOf(container).working, isNull);
      });
    }

    test('another refusal is returned without a reload', () async {
      final repository = FakeChairsNowRepository()
        ..failing = 'seat'
        ..error = const ApiError(code: 'network_error');
      final (_, viewModel) = await open(repository);

      expect((await viewModel.seat(11, [20]))?.code, 'network_error');
      expect(repository.nowLoads, [4]);
    });

    test('a second seat while one runs is not sent', () async {
      final repository = FakeChairsNowRepository()..gate = Completer<void>();
      final (container, viewModel) = await open(repository);

      final first = viewModel.seat(11, [20]);
      expect(stateOf(container).working, 11);
      expect(await viewModel.seat(14, [21]), isNull);
      repository.gate!.complete();
      await first;

      expect(repository.seats, hasLength(1));
    });

    test('test_us26_free_calls_the_api_once_and_refreshes', () async {
      final repository = FakeChairsNowRepository()
        ..afterFree = clinicNowFreed();
      final (container, viewModel) = await open(repository);

      final error = await viewModel.free(12);

      expect(error, isNull);
      expect(repository.frees, [12]);
      expect(repository.nowLoads, [4, 4]);
      final chair = stateOf(container).board.chair(12)!;
      expect(stateOf(container).board.shownOf(chair), ChairShown.available);
    });

    test('free refuses a chair nobody sits at, without the API', () async {
      final repository = FakeChairsNowRepository();
      final (_, viewModel) = await open(repository);

      expect((await viewModel.free(11))?.code, 'chair_not_busy');
      expect(repository.frees, isEmpty);
    });

    test('chair_not_busy from the server reloads the table', () async {
      final repository = FakeChairsNowRepository()
        ..failing = 'free'
        ..error = const ApiError(code: 'chair_not_busy', statusCode: 409)
        ..afterFree = clinicNowFreed();
      final (container, viewModel) = await open(repository);

      expect((await viewModel.free(12))?.code, 'chair_not_busy');
      expect(repository.nowLoads, [4, 4]);
      final chair = stateOf(container).board.chair(12)!;
      expect(stateOf(container).board.shownOf(chair), ChairShown.available);
    });
  });

  group('students to seat', () {
    Future<(ProviderContainer, SeatStudentsViewModel)> open(
      FakeChairsNowRepository repository,
    ) async {
      final container = chairsNowContainer(repository);
      addTearDown(container.dispose);
      final sub = container.listen(seatStudentsViewModelProvider(4), (_, _) {});
      addTearDown(sub.close);
      await container.read(seatStudentsViewModelProvider(4).future);
      return (
        container,
        container.read(seatStudentsViewModelProvider(4).notifier),
      );
    }

    SeatStudentsState stateOf(ProviderContainer container) =>
        container.read(seatStudentsViewModelProvider(4)).value!;

    test('loads the students in the server order, planned first', () async {
      final repository = FakeChairsNowRepository();
      final (container, _) = await open(repository);

      expect(repository.searches, [(4, null)]);
      expect(stateOf(container).results.map((s) => s.id), [20, 21, 22, 23, 7]);
      expect(stateOf(container).selected, isEmpty);
      expect(stateOf(container).canContinue, isFalse);
    });

    test('test_us26_at_most_three_students', () async {
      final (container, viewModel) = await open(FakeChairsNowRepository());

      expect(viewModel.toggle(seatable()), SeatToggle.added);
      expect(viewModel.toggle(seatable(id: 21)), SeatToggle.added);
      expect(viewModel.toggle(seatable(id: 22)), SeatToggle.added);
      expect(viewModel.toggle(seatable(id: 23)), SeatToggle.full);
      expect(stateOf(container).selectedIds, [20, 21, 22]);
      expect(stateOf(container).canContinue, isTrue);

      expect(viewModel.toggle(seatable(id: 21)), SeatToggle.removed);
      expect(stateOf(container).selectedIds, [20, 22]);
    });

    test('a student seated elsewhere cannot be chosen', () async {
      final (container, viewModel) = await open(FakeChairsNowRepository());

      expect(viewModel.toggle(seatable(id: 7, chairId: 12)), SeatToggle.seated);
      expect(stateOf(container).selected, isEmpty);
    });

    test('a search keeps the chosen students', () async {
      final repository = FakeChairsNowRepository();
      final (container, viewModel) = await open(repository);
      viewModel.toggle(seatable());

      await viewModel.search('Sami');

      expect(repository.searches.last, (4, 'Sami'));
      expect(stateOf(container).query, 'Sami');
      expect(stateOf(container).results.map((s) => s.id), [21]);
      expect(stateOf(container).selectedIds, [20]);
    });

    test('a failed search keeps the list and says so', () async {
      final repository = FakeChairsNowRepository();
      final (container, viewModel) = await open(repository);

      repository.error = const ApiError(code: 'network_error');
      await viewModel.search('x');

      expect(stateOf(container).searchFailed, isTrue);
      expect(stateOf(container).results, hasLength(5));
    });

    test('reload drops chosen students now seated elsewhere', () async {
      final repository = FakeChairsNowRepository();
      final (container, viewModel) = await open(repository);
      viewModel
        ..toggle(seatable())
        ..toggle(seatable(id: 21));

      repository.studentList = [
        seatable(chairId: 11),
        seatable(id: 21, nameAr: 'سامي علي', nameEn: 'Sami Ali'),
      ];
      await viewModel.reload();

      expect(stateOf(container).selectedIds, [21]);
    });
  });
}
