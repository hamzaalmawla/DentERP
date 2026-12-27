import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../shared/lookups/lookups_providers.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/media.dart';
import '../model/approvals_repository.dart';
import '../model/diagnosis_review.dart';
import 'approvals_providers.dart';

/// What the diagnosis review screen shows.
class DiagnosisReviewState {
  const DiagnosisReviewState({required this.review, this.deciding = false});

  final DiagnosisReview review;

  /// An approve, a return or an added X-ray is on its way; the buttons wait.
  final bool deciding;

  DiagnosisReviewState copyWith({DiagnosisReview? review, bool? deciding}) =>
      DiagnosisReviewState(
        review: review ?? this.review,
        deciding: deciding ?? this.deciding,
      );
}

/// The read-only review of one diagnosis (SV-04) and the supervisor's decision on it
/// (US-13): approve, or return with a comment.
class DiagnosisReviewViewModel extends AsyncNotifier<DiagnosisReviewState> {
  DiagnosisReviewViewModel(this.diagnosisId);

  final int diagnosisId;

  @override
  Future<DiagnosisReviewState> build() async {
    final repository = ref.read(approvalsRepositoryProvider);
    final diagnosis = await repository.diagnosis(diagnosisId);
    final patient = repository.patient(diagnosis.patientId);
    final lookups = ref.read(lookupsProvider.future);
    await Future.wait<Object?>([patient, lookups]);
    return DiagnosisReviewState(
      review: DiagnosisReview(
        diagnosis: diagnosis,
        patient: await patient,
        lookups: await lookups,
      ),
    );
  }

  /// Loads the review again (retry after a failure).
  void retry() => ref.invalidateSelf();

  /// Approves the diagnosis. Null on success, otherwise the error to show.
  Future<ApiError?> approve() =>
      _decide((repository) => repository.approve(diagnosisId));

  /// Returns the diagnosis to the student with [comment]. A blank comment is refused here
  /// with `comment_required`, without asking the server. Null on success.
  Future<ApiError?> returnToStudent(String comment) async {
    if (!isReturnCommentValid(comment)) {
      return const ApiError(code: commentRequired);
    }
    return _decide(
      (repository) => repository.returnToStudent(diagnosisId, comment.trim()),
    );
  }

  /// Adds the X-ray [mediaId] to the diagnosis (SV-16); it still waits for the decision.
  /// Null on success, otherwise the error to show.
  Future<ApiError?> addXray(int mediaId) =>
      _decide((repository) => repository.addXray(diagnosisId, mediaId));

  Future<ApiError?> _decide(
    Future<Diagnosis> Function(ApprovalsRepository repository) call,
  ) async {
    final current = state.value;
    if (current == null || current.deciding || !current.review.canDecide) {
      return null;
    }
    state = AsyncData(current.copyWith(deciding: true));
    try {
      final diagnosis = await call(ref.read(approvalsRepositoryProvider));
      state = AsyncData(
        DiagnosisReviewState(
          review: DiagnosisReview(
            diagnosis: diagnosis,
            patient: current.review.patient,
            lookups: current.review.lookups,
          ),
        ),
      );
      return null;
    } on ApiError catch (error) {
      state = AsyncData(current.copyWith(deciding: false));
      return error;
    }
  }
}

/// The signed links of one X-ray, for its thumbnail and the full screen view. Kept while
/// the review is open; a failure shows a broken-image tile.
final xrayLinksProvider = FutureProvider.autoDispose.family<MediaLinks, int>(
  (ref, mediaId) => ref.read(approvalsRepositoryProvider).media(mediaId),
  retry: noApprovalsRetry,
);

/// The API's code for a return without a comment; the app uses it for the same check.
const commentRequired = 'comment_required';

final diagnosisReviewViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<DiagnosisReviewViewModel, DiagnosisReviewState, int>(
      DiagnosisReviewViewModel.new,
      retry: noApprovalsRetry,
    );
