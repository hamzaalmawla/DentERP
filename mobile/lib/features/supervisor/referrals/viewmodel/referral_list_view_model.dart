import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/referrals.dart';
import '../model/referrals.dart';
import '../model/referrals_repository.dart';
import 'referrals_providers.dart';

/// The inbox or the sent list of my clinics (SV-06), with a status filter that the server
/// applies, and accept and reject on the inbox. Refresh keeps the filter.
class ReferralListViewModel extends AsyncNotifier<ReferralList> {
  ReferralListViewModel(this.direction);

  final ReferralDirection direction;

  @override
  Future<ReferralList> build() async {
    final status = state.value?.status;
    final repository = ref.read(referralsRepositoryProvider);
    final referrals = repository.referrals(
      direction: direction,
      status: status,
    );
    final clinics = repository.clinics();
    // Waits for both; the first failure (an `ApiError`) is thrown as it is.
    await Future.wait<Object?>([referrals, clinics]);
    return buildReferralList(
      direction: direction,
      referrals: await referrals,
      clinics: await clinics,
      status: status,
    );
  }

  /// Shows the referrals of one [status], or of every status when null.
  Future<void> selectStatus(ReferralStatus? status) async {
    final list = state.value;
    if (list == null || list.status == status) return;
    state = AsyncData(list.withStatus(status));
    await refresh();
  }

  /// Loads the list again (pull to refresh, retry, after an action).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }

  /// Accepts referral [referralId] (a referral just sent to my clinic). Null on success,
  /// otherwise the error to show.
  Future<ApiError?> accept(int referralId) => _act(
    referralId,
    (list, referral) => list.canAccept(referral),
    (repository) => repository.accept(referralId),
  );

  /// Rejects referral [referralId] with [reason]. A blank reason is refused here with
  /// `reason_required`, without asking the server.
  Future<ApiError?> reject(int referralId, String reason) async {
    if (!isRejectReasonValid(reason)) {
      return const ApiError(code: reasonRequired);
    }
    return _act(
      referralId,
      (list, referral) => list.canReject(referral),
      (repository) => repository.reject(referralId, reason.trim()),
    );
  }

  /// Sends one action and loads the list again. A second call while one runs, or an
  /// action the referral does not allow, sends nothing. When the referral moved meanwhile
  /// (`referral_status`, or gone), the list is loaded again too.
  Future<ApiError?> _act(
    int referralId,
    bool Function(ReferralList list, Referral referral) allowed,
    Future<Referral> Function(ReferralsRepository repository) call,
  ) async {
    final current = state.value;
    if (current == null || current.busyId != null) return null;
    final referral = current.referrals
        .where((r) => r.id == referralId)
        .firstOrNull;
    if (referral == null || !allowed(current, referral)) return null;
    state = AsyncData(current.withBusy(referralId));
    try {
      await call(ref.read(referralsRepositoryProvider));
    } on ApiError catch (error) {
      if (error.code == referralStatusCode || error.statusCode == 404) {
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

final referralListViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<ReferralListViewModel, ReferralList, ReferralDirection>(
      ReferralListViewModel.new,
      retry: noReferralsRetry,
    );
