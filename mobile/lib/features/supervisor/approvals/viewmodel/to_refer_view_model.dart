import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/diagnoses.dart';
import 'approvals_providers.dart';

/// The approved diagnoses with plan items still to refer (SV-05), so a patient is not
/// forgotten once their diagnosis leaves the approvals queue.
class ToReferViewModel extends AsyncNotifier<List<DiagnosisToRefer>> {
  @override
  Future<List<DiagnosisToRefer>> build() =>
      ref.read(approvalsRepositoryProvider).diagnosesToRefer();

  /// Loads the list again (pull to refresh, retry, or back from a diagnosis).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }
}

final toReferViewModelProvider =
    AsyncNotifierProvider.autoDispose<ToReferViewModel, List<DiagnosisToRefer>>(
      ToReferViewModel.new,
      retry: noApprovalsRetry,
    );
