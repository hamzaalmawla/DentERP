import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/enums.dart';
import '../model/approvals_queue.dart';
import 'approvals_providers.dart';

/// The approvals queue (SV-04, SV-07), opened on [initialType] (the home's diagnoses or
/// steps row) or on everything. Filters run on the phone; refresh asks the server again
/// and keeps the filter.
class ApprovalsQueueViewModel extends AsyncNotifier<ApprovalsQueue> {
  ApprovalsQueueViewModel(this.initialType);

  final ApprovalItemType? initialType;

  @override
  Future<ApprovalsQueue> build() async {
    final previous = state.value;
    final repository = ref.read(approvalsRepositoryProvider);
    final items = repository.queue();
    final clinics = repository.clinics();
    // Waits for both; the first failure (an `ApiError`) is thrown as it is.
    await Future.wait<Object?>([items, clinics]);
    return buildApprovalsQueue(
      items: await items,
      clinics: await clinics,
      clinicId: previous?.clinicId,
      type: previous == null ? initialType : previous.type,
    );
  }

  /// Shows the items of one clinic, or of all of them when [clinicId] is null.
  void selectClinic(int? clinicId) {
    final queue = state.value;
    if (queue != null) state = AsyncData(queue.withClinic(clinicId));
  }

  /// Shows one type, or diagnoses and steps when [type] is null.
  void selectType(ApprovalItemType? type) {
    final queue = state.value;
    if (queue != null) state = AsyncData(queue.withType(type));
  }

  /// Loads the queue again (pull to refresh, retry, or back from a review).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }
}

final approvalsQueueViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<ApprovalsQueueViewModel, ApprovalsQueue, ApprovalItemType?>(
      ApprovalsQueueViewModel.new,
      retry: noApprovalsRetry,
    );
