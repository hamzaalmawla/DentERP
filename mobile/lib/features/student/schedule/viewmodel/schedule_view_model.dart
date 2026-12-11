import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../profile/viewmodel/profile_providers.dart';
import '../model/schedule_day.dart';
import 'schedule_providers.dart';

/// My schedule (ST-12): the logged-in student's chairs and sessions for the coming days,
/// by day. Read only; the schedule is changed on the dashboard.
class ScheduleViewModel extends AsyncNotifier<List<ScheduleDay>> {
  @override
  Future<List<ScheduleDay>> build() async {
    final repository = ref.watch(scheduleRepositoryProvider);
    final clock = ref.watch(scheduleClockProvider);
    final me = await ref.watch(myProfileProvider.future);
    final entries = await repository.load();
    return groupSchedule(entries, studentId: me.id, today: clock());
  }

  /// Loads the schedule again (pull to refresh, or retry after a failure).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }
}

/// No automatic retry: a failure shows at once with a retry button, and pull to refresh
/// loads again.
final scheduleViewModelProvider =
    AsyncNotifierProvider.autoDispose<ScheduleViewModel, List<ScheduleDay>>(
      ScheduleViewModel.new,
      retry: _noRetry,
    );

Duration? _noRetry(int retryCount, Object error) => null;
