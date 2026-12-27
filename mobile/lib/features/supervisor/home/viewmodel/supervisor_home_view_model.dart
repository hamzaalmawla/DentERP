import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/supervisor_home.dart';
import 'supervisor_home_providers.dart';

/// The supervisor home (SV-02): loads the five lists at once and counts them. Read only;
/// each count opens its own screen.
class SupervisorHomeViewModel extends AsyncNotifier<SupervisorHome> {
  @override
  Future<SupervisorHome> build() async {
    final repository = ref.watch(supervisorHomeRepositoryProvider);
    final approvals = repository.approvals();
    final schedule = repository.todaySchedule();
    final referrals = repository.newReferrals();
    final queue = repository.diagnosisQueue();
    final toRefer = repository.diagnosesToRefer();
    // Waits for all five; the first failure (an `ApiError`) is thrown as it is.
    await Future.wait<Object?>([
      approvals,
      schedule,
      referrals,
      queue,
      toRefer,
    ]);
    return buildSupervisorHome(
      approvals: await approvals,
      schedule: await schedule,
      referrals: await referrals,
      queue: await queue,
      toRefer: await toRefer,
    );
  }

  /// Loads the home again (pull to refresh, or retry after a failure).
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
final supervisorHomeViewModelProvider =
    AsyncNotifierProvider.autoDispose<SupervisorHomeViewModel, SupervisorHome>(
      SupervisorHomeViewModel.new,
      retry: _noRetry,
    );

Duration? _noRetry(int retryCount, Object error) => null;
