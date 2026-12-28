import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../shared/grading/grading.dart';
import '../../../../shared/lookups/lookups_providers.dart';
import '../model/step_review.dart';
import '../model/step_review_repository.dart';
import 'step_review_providers.dart';

/// Which step to review: the API reads a step through its case (`GET cases/{id}/`).
typedef StepReviewArgs = ({int caseId, int stepId});

/// What the step review screen shows.
class StepReviewState {
  const StepReviewState({required this.review, this.grade, this.busy = false});

  final StepReview review;

  /// The grade entered so far; null while there is none that fits the scheme.
  final Grade? grade;

  /// An approve, a return, an added X-ray or a complete is on its way; the actions wait.
  final bool busy;

  bool get canApprove => !busy && review.canApproveWith(grade);

  StepReviewState copyWith({StepReview? review, bool? busy}) => StepReviewState(
    review: review ?? this.review,
    grade: grade,
    busy: busy ?? this.busy,
  );

  StepReviewState withGrade(Grade? grade) =>
      StepReviewState(review: review, grade: grade, busy: busy);
}

/// The review of one submitted step (SV-07) and the supervisor's decision on it (US-07):
/// grade and approve, or return with a comment; then, once every step of the case is
/// approved, confirm the case complete (SV-08, US-16).
class StepReviewViewModel extends AsyncNotifier<StepReviewState> {
  StepReviewViewModel(this.args);

  final StepReviewArgs args;

  @override
  Future<StepReviewState> build() async {
    final repository = ref.read(stepReviewRepositoryProvider);
    final detail = await repository.caseDetail(args.caseId);
    final patient = repository.patient(detail.caseRecord.patientId);
    final lookups = ref.read(lookupsProvider.future);
    await Future.wait<Object?>([patient, lookups]);
    return StepReviewState(
      review: StepReview(
        detail: detail,
        stepId: args.stepId,
        patient: await patient,
        lookups: await lookups,
      ),
    );
  }

  /// Loads the review again (retry after a failure).
  void retry() => ref.invalidateSelf();

  /// Checks the lookups with the server and loads the review again, for a step whose
  /// grading scheme the cached lookups do not have yet.
  Future<void> refreshLookups() async {
    try {
      await ref.read(lookupsRepositoryProvider).refresh();
    } on Object {
      // Offline or refused: the reload below shows the cached lists again.
    }
    ref
      ..invalidate(lookupsProvider)
      ..invalidateSelf();
  }

  /// The grade the input gives: one that fits the scheme, or null.
  void setGrade(Grade? grade) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.withGrade(grade));
  }

  /// Approves the step with the grade entered. Null on success (or when there is nothing
  /// to send), otherwise the error to show.
  Future<ApiError?> approve() async {
    final current = state.value;
    if (current == null || !current.canApprove) return null;
    return _send(
      current,
      (repository) async => current.review.withStep(
        await repository.approve(args.stepId, approveRequest(current.grade)),
      ),
    );
  }

  /// Returns the step to the student with [comment]. A blank comment is refused here with
  /// `comment_required`, without asking the server. Null on success.
  Future<ApiError?> returnToStudent(String comment) async {
    if (!isReturnCommentValid(comment)) {
      return const ApiError(code: commentRequired);
    }
    final current = state.value;
    if (current == null || current.busy || !current.review.canDecide) {
      return null;
    }
    return _send(
      current,
      (repository) async => current.review.withStep(
        await repository.returnToStudent(args.stepId, comment.trim()),
      ),
    );
  }

  /// Adds the X-ray [mediaId] to the step (SV-16); it still waits for the decision and the
  /// grade entered so far stays. Null on success, otherwise the error to show.
  Future<ApiError?> addXray(int mediaId) async {
    final current = state.value;
    if (current == null || current.busy || !current.review.canDecide) {
      return null;
    }
    return _send(
      current,
      (repository) async => current.review.withStep(
        await repository.addXray(args.stepId, mediaId),
      ),
    );
  }

  /// Confirms the case complete once every step is approved. Null on success.
  Future<ApiError?> complete() async {
    final current = state.value;
    if (current == null || current.busy || !current.review.canComplete) {
      return null;
    }
    return _send(
      current,
      (repository) async =>
          current.review.withDetail(await repository.complete(args.caseId)),
    );
  }

  Future<ApiError?> _send(
    StepReviewState current,
    Future<StepReview> Function(StepReviewRepository repository) call,
  ) async {
    state = AsyncData(current.copyWith(busy: true));
    try {
      final review = await call(ref.read(stepReviewRepositoryProvider));
      state = AsyncData(StepReviewState(review: review, grade: current.grade));
      return null;
    } on ApiError catch (error) {
      state = AsyncData(current.copyWith(busy: false));
      return error;
    }
  }
}

/// The API's code for a return without a comment; the app uses it for the same check.
const commentRequired = 'comment_required';

final stepReviewViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<StepReviewViewModel, StepReviewState, StepReviewArgs>(
      StepReviewViewModel.new,
      retry: noStepReviewRetry,
    );
