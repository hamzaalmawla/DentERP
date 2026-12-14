import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../shared/lookups/lookups_providers.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/lookups.dart';
import '../model/maintenance_chairs.dart';
import 'maintenance_chairs_providers.dart';
import 'maintenance_clinics_view_model.dart';

/// The answer to "set in / out of service".
sealed class ChairStatusOutcome {
  const ChairStatusOutcome();
}

/// The chair has its new status.
final class ChairStatusChanged extends ChairStatusOutcome {
  const ChairStatusChanged(this.result);

  final ChairStatusResult result;
}

/// The reason is missing or too long; nothing was sent.
final class ChairStatusInvalid extends ChairStatusOutcome {
  const ChairStatusInvalid(this.problem);

  final ChairReasonProblem problem;
}

/// The chair cannot change now (an open blocking ticket keeps it out of service).
final class ChairStatusNotAllowed extends ChairStatusOutcome {
  const ChairStatusNotAllowed();
}

/// The API refused the change.
final class ChairStatusFailed extends ChairStatusOutcome {
  const ChairStatusFailed(this.error);

  final ApiError error;
}

/// A change is on its way already.
final class ChairStatusBusy extends ChairStatusOutcome {
  const ChairStatusBusy();
}

/// A chair's detail and whether a status change is being sent.
class ChairDetailState {
  const ChairDetailState({required this.detail, this.saving = false});

  final ChairDetail detail;
  final bool saving;

  ChairDetailState copyWith({ChairDetail? detail, bool? saving}) =>
      ChairDetailState(
        detail: detail ?? this.detail,
        saving: saving ?? this.saving,
      );
}

/// Chair detail (MT-07, MT-08): the chair's status, its rounds and tickets, and setting it
/// in or out of service with a reason.
class ChairDetailViewModel extends AsyncNotifier<ChairDetailState> {
  ChairDetailViewModel(this.chairId);

  final int chairId;

  @override
  Future<ChairDetailState> build() async {
    final history = await ref
        .read(maintenanceChairsRepositoryProvider)
        .history(chairId);
    // The names of fault categories and checklist items; the history shows without them
    // when the lookups cannot be loaded.
    Lookups? lookups;
    try {
      lookups = await ref.read(lookupsProvider.future);
    } on Object {
      lookups = null;
    }
    return ChairDetailState(
      detail: ChairDetail(
        history: history,
        categories: lookups?.faultCategories ?? const [],
        checklistItems: lookups?.checklistItems ?? const [],
      ),
    );
  }

  /// Loads the chair again (pull to refresh, retry).
  Future<void> refresh() async {
    final s = state.value;
    if (s == null) {
      ref.invalidateSelf();
      try {
        await future;
      } on Object {
        // The failure is shown from the state.
      }
      return;
    }
    try {
      final history = await ref
          .read(maintenanceChairsRepositoryProvider)
          .history(chairId);
      final now = state.value ?? s;
      state = AsyncData(now.copyWith(detail: now.detail.withHistory(history)));
    } on ApiError {
      // The chair shown stays; the next pull tries again.
    }
  }

  /// Sets the chair to the other status ([nextChairStatus]) with [reason] (MT-07). The
  /// reason is required. The clinics list is loaded again so its counts follow.
  Future<ChairStatusOutcome> changeStatus(String reason) async {
    final s = state.value;
    if (s == null || s.saving) return const ChairStatusBusy();
    if (chairReasonProblem(reason) case final problem?) {
      return ChairStatusInvalid(problem);
    }
    if (!s.detail.canChangeStatus) return const ChairStatusNotAllowed();
    state = AsyncData(s.copyWith(saving: true));
    try {
      final result = await ref
          .read(maintenanceChairsRepositoryProvider)
          .setStatus(chairId, nextChairStatus(s.detail.status), reason.trim());
      final now = state.value ?? s;
      state = AsyncData(
        ChairDetailState(
          detail: now.detail.withHistory(
            now.detail.history.copyWith(status: result.status),
          ),
        ),
      );
      ref.invalidate(maintenanceClinicsViewModelProvider);
      await refresh();
      return ChairStatusChanged(result);
    } on ApiError catch (error) {
      final now = state.value ?? s;
      state = AsyncData(now.copyWith(saving: false));
      // A blocking ticket opened meanwhile: show it.
      if (error.code == 'chair_has_blocking_ticket') await refresh();
      return ChairStatusFailed(error);
    }
  }
}

final chairDetailViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<ChairDetailViewModel, ChairDetailState, int>(
      ChairDetailViewModel.new,
      retry: noMaintenanceChairsRetry,
    );
