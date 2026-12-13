import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../shared/models/referrals.dart';
import '../model/referrals.dart';
import 'referrals_providers.dart';

/// The students an accepted referral can be given to, and the assignment.
class ReferralCandidates {
  const ReferralCandidates({
    required this.candidates,
    this.assigningId,
    this.assigned,
  });

  /// The eligible students in the server's order (fewest completed cases first).
  final List<Candidate> candidates;

  /// The student being assigned now, while the request runs.
  final int? assigningId;

  /// The answer of the assignment, once it succeeded.
  final ReferralAssigned? assigned;
}

/// The eligible students of referral [referralId] with their progress (SV-06, US-15,
/// BR-05): only the students the server lists for the referral are offered, and only
/// they can be assigned.
class ReferralCandidatesViewModel extends AsyncNotifier<ReferralCandidates> {
  ReferralCandidatesViewModel(this.referralId);

  final int referralId;

  @override
  Future<ReferralCandidates> build() async {
    final candidates = await ref
        .read(referralsRepositoryProvider)
        .eligibleStudents(referralId);
    return ReferralCandidates(candidates: List.unmodifiable(candidates));
  }

  /// Loads the list again (retry after a failure).
  void retry() => ref.invalidateSelf();

  /// Gives the referral to student [studentId] with one request. Null on success,
  /// otherwise the error to show. A student not in the list is refused here with
  /// `student_not_eligible`; a second call while one runs, or after it succeeded,
  /// sends nothing.
  Future<ApiError?> assign(int studentId) async {
    final current = state.value;
    if (current == null ||
        current.assigningId != null ||
        current.assigned != null) {
      return null;
    }
    if (!current.candidates.any((c) => c.studentId == studentId)) {
      return const ApiError(code: studentNotEligible);
    }
    state = AsyncData(
      ReferralCandidates(
        candidates: current.candidates,
        assigningId: studentId,
      ),
    );
    try {
      final assigned = await ref
          .read(referralsRepositoryProvider)
          .assign(referralId, studentId);
      state = AsyncData(
        ReferralCandidates(candidates: current.candidates, assigned: assigned),
      );
      return null;
    } on ApiError catch (error) {
      state = AsyncData(current);
      return error;
    }
  }
}

final referralCandidatesViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<ReferralCandidatesViewModel, ReferralCandidates, int>(
      ReferralCandidatesViewModel.new,
      retry: noReferralsRetry,
    );
