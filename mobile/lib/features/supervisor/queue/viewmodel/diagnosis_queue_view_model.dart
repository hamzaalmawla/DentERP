import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../shared/models/patients.dart';
import '../model/diagnosis_queue.dart';
import '../model/diagnosis_queue_repository.dart';
import 'diagnosis_queue_providers.dart';

/// The diagnosis queue (SV-03, US-10): the patients waiting in my diagnosis clinics. The
/// clinic filter runs on the phone; refresh asks the server again and keeps the filter.
class DiagnosisQueueViewModel extends AsyncNotifier<DiagnosisQueue> {
  @override
  Future<DiagnosisQueue> build() async {
    final previous = state.value;
    final repository = ref.read(diagnosisQueueRepositoryProvider);
    final entries = repository.queue();
    final clinics = repository.clinics();
    // Waits for both; the first failure (an `ApiError`) is thrown as it is.
    await Future.wait<Object?>([entries, clinics]);
    return buildDiagnosisQueue(
      entries: await entries,
      clinics: await clinics,
      clinicId: previous?.clinicId,
    );
  }

  /// Shows the patients of one clinic, or of all of them when [clinicId] is null.
  void selectClinic(int? clinicId) {
    final queue = state.value;
    if (queue != null) state = AsyncData(queue.withClinic(clinicId));
  }

  /// Loads the queue again (pull to refresh, retry).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }

  /// Gives the patient of entry [entryId] to student [studentId] with one request, then
  /// loads the queue again. Null on success, otherwise the error to show. A second call
  /// while one runs sends nothing. When the patient is no longer waiting (another
  /// supervisor was quicker), the queue is loaded again too.
  Future<ApiError?> assign(int entryId, int studentId) =>
      _change(entryId, (repository) => repository.assign(entryId, studentId));

  /// Takes the patient of entry [entryId], who left, out of the queue with a [reason]
  /// (DB-20). Answers like [assign].
  Future<ApiError?> cancel(int entryId, String reason) => _change(
    entryId,
    (repository) => repository.cancel(entryId, reason.trim()),
  );

  Future<ApiError?> _change(
    int entryId,
    Future<QueueEntry> Function(DiagnosisQueueRepository repository) request,
  ) async {
    final current = state.value;
    if (current == null || current.busyId != null) return null;
    state = AsyncData(current.withBusy(entryId));
    try {
      await request(ref.read(diagnosisQueueRepositoryProvider));
    } on ApiError catch (error) {
      if (error.code == queueEntryNotWaiting) {
        await refresh();
      } else {
        final now = state.value;
        if (now != null) state = AsyncData(now.withBusy(null));
      }
      return error;
    }
    await refresh();
    return null;
  }
}

/// The server's code for an entry that was assigned or closed meanwhile.
const queueEntryNotWaiting = 'queue_entry_not_waiting';

final diagnosisQueueViewModelProvider =
    AsyncNotifierProvider.autoDispose<DiagnosisQueueViewModel, DiagnosisQueue>(
      DiagnosisQueueViewModel.new,
      retry: noDiagnosisQueueRetry,
    );
