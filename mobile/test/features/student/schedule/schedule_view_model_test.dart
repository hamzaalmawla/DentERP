import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/student/schedule/model/schedule_day.dart';
import 'package:spu_dental/features/student/schedule/viewmodel/schedule_view_model.dart';

import 'schedule_fixtures.dart';

void main() {
  /// Waits until the schedule has loaded or failed.
  Future<AsyncValue<List<ScheduleDay>>> settled(ProviderContainer container) async {
    final done = Completer<void>();
    final sub = container.listen(scheduleViewModelProvider, (_, next) {
      if (!next.isLoading && !done.isCompleted) done.complete();
    }, fireImmediately: true);
    addTearDown(sub.close);
    await done.future;
    return container.read(scheduleViewModelProvider);
  }

  test('starts loading', () {
    final container = scheduleContainer(FakeScheduleRepository([entry()]));
    addTearDown(container.dispose);

    expect(container.read(scheduleViewModelProvider), isA<AsyncLoading<List<ScheduleDay>>>());
  });

  test('test_st12_groups_my_chairs_by_day_and_session_time', () async {
    final container = scheduleContainer(
      FakeScheduleRepository([
        entry(assignmentId: 3, day: '2026-12-14', sessionId: 1),
        entry(assignmentId: 2, day: '2026-12-12', sessionId: 2, startTime: '12:00:00'),
        entry(assignmentId: 1, day: '2026-12-12', sessionId: 1, startTime: '08:00:00'),
        entry(assignmentId: 4, day: '2026-12-13', sessionId: 1),
      ]),
    );
    addTearDown(container.dispose);

    final days = (await settled(container)).requireValue;

    expect(days.map((d) => d.day), [
      DateTime(2026, 12, 12),
      DateTime(2026, 12, 13),
      DateTime(2026, 12, 14),
    ]);
    expect(days.map((d) => d.daysFromToday), [0, 1, 2]);
    expect(days.first.entries.map((e) => e.assignmentId), [1, 2]);
    expect(days[1].entries.single.assignmentId, 4);
  });

  test('test_st12_shows_only_my_chairs', () async {
    final container = scheduleContainer(
      FakeScheduleRepository([
        entry(assignmentId: 1, chair: '3'),
        entry(assignmentId: 2, chair: '8', studentId: otherId),
        entry(assignmentId: 3, day: '2026-12-15', chair: '9', studentId: otherId),
      ]),
    );
    addTearDown(container.dispose);

    final days = (await settled(container)).requireValue;

    expect(days, hasLength(1));
    expect(days.single.entries.map((e) => e.chairDisplayName), ['3']);
    expect(days.expand((d) => d.entries).every((e) => e.studentId == myId), isTrue);
  });

  test('test_st12_empty_when_nothing_is_planned', () async {
    final container = scheduleContainer(FakeScheduleRepository());
    addTearDown(container.dispose);

    expect((await settled(container)).requireValue, isEmpty);
  });

  test('test_st12_error_is_kept_and_retry_loads_again', () async {
    final repository = FakeScheduleRepository([entry()])
      ..error = const ApiError(code: ApiError.networkError, message: 'offline');
    final container = scheduleContainer(repository);
    addTearDown(container.dispose);

    final failed = await settled(container);
    expect(failed.error, isA<ApiError>());

    repository.error = null;
    await container.read(scheduleViewModelProvider.notifier).refresh();

    expect(container.read(scheduleViewModelProvider).requireValue.single.entries, hasLength(1));
    expect(repository.calls, 2);
  });

  test('test_st12_refresh_while_still_failing_keeps_the_error', () async {
    final repository = FakeScheduleRepository()
      ..error = const ApiError(code: ApiError.networkError, message: 'offline');
    final container = scheduleContainer(repository);
    addTearDown(container.dispose);
    await settled(container);

    await container.read(scheduleViewModelProvider.notifier).refresh();

    expect(container.read(scheduleViewModelProvider).error, isA<ApiError>());
  });
}
