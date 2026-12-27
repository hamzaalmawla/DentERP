import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/workcards.dart';
import 'step_review_providers.dart';

/// The cases whose steps are all approved and that nobody confirmed yet (SV-08), so a case is
/// not forgotten when the last step was left without confirming.
class CasesToCompleteViewModel extends AsyncNotifier<List<CaseToComplete>> {
  @override
  Future<List<CaseToComplete>> build() =>
      ref.read(stepReviewRepositoryProvider).casesToComplete();

  /// Loads the list again (pull to refresh, retry, or back from a case).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }
}

final casesToCompleteViewModelProvider =
    AsyncNotifierProvider.autoDispose<
      CasesToCompleteViewModel,
      List<CaseToComplete>
    >(CasesToCompleteViewModel.new, retry: noStepReviewRetry);
