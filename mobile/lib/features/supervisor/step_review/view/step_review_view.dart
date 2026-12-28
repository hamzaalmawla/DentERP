import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/grading/grading.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../sensor/view/sensor_images_view.dart';
import '../model/step_review.dart';
import '../viewmodel/step_review_view_model.dart';
import 'step_photo_views.dart';

/// The step review (SV-07): the photos full screen with zoom, the student's note and the
/// grade input built from the step's grading scheme; approve (two taps after opening: the
/// grade, then approve) or return with a required comment (US-07). Once every step of the
/// case is approved, "Confirm case complete" (SV-08, US-16).
///
/// After a return, an approval that leaves the case waiting, or a completion, the screen
/// closes itself through [onDecided], or pops by default. After approving the last step it
/// stays open to offer the completion.
class StepReviewView extends ConsumerWidget {
  const StepReviewView({
    super.key,
    required this.caseId,
    required this.stepId,
    this.onDecided,
  });

  final int caseId;
  final int stepId;

  /// Called when the supervisor is done with this screen.
  final void Function(BuildContext context)? onDecided;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = stepReviewViewModelProvider((
      caseId: caseId,
      stepId: stepId,
    ));
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    StepReviewState? current() => ref.read(provider).value;
    final review = state.value?.review;
    final step = review?.step;
    final title = step == null
        ? l10n.stepReviewTitle
        : l10n.stepReviewStep(
            step.order,
            l10n.localeName == 'ar' ? step.nameAr : step.nameEn,
          );
    // A long step name takes a second line instead of being cut.
    final titleLines = AppBarTitle.linesFor(context, title);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: AppBarTitle.toolbarHeightFor(context, titleLines),
        title: review == null || step == null
            ? Text(title)
            : AppBarTitle(
                title: title,
                titleLines: titleLines,
                // The patient and the tooth.
                subtitle: [
                  review.patient.patient.fullName,
                  if (review.caseRecord.tooth case final tooth?)
                    l10n.stepReviewTooth(tooth),
                ].join(' · '),
              ),
      ),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('stepReview.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.stepReviewLoadFailed,
          onRetry: viewModel.retry,
        ),
        AsyncValue(:final value?) when value.review.step == null => EmptyState(
          key: const ValueKey('stepReview.notFound'),
          message: l10n.stepReviewNotFound,
        ),
        AsyncValue(:final value?) => Column(
          children: [
            PatientAlertBanner(alerts: value.review.patient.alerts),
            Expanded(
              child: _Sections(
                state: value,
                onGrade: viewModel.setGrade,
                onXray: (mediaId) => _addXray(context, viewModel, mediaId),
              ),
            ),
          ],
        ),
        _ => const LoadingState(),
      },
      bottomNavigationBar: switch (state) {
        AsyncData(:final value) when value.review.step != null =>
          _DecisionPanel(
            state: value,
            onGrade: viewModel.setGrade,
            onRefreshLookups: viewModel.refreshLookups,
            onApprove: () => _approve(context, viewModel, current),
            onReturn: () => _return(context, viewModel),
            onComplete: () => _complete(context, viewModel),
          ),
        _ => null,
      },
    );
  }

  Future<void> _approve(
    BuildContext context,
    StepReviewViewModel viewModel,
    StepReviewState? Function() current,
  ) async {
    final l10n = AppLocalizations.of(context);
    // A second tap while the first is on its way sends nothing and says nothing.
    if (!(current()?.canApprove ?? false)) return;
    final error = await viewModel.approve();
    if (!context.mounted) return;
    final ready = current()?.review.canComplete ?? false;
    _finish(context, error, l10n.stepReviewApproved, close: !ready);
  }

  Future<void> _return(
    BuildContext context,
    StepReviewViewModel viewModel,
  ) async {
    final l10n = AppLocalizations.of(context);
    final comment = await showDialog<String>(
      context: context,
      builder: (_) => const StepReturnCommentDialog(),
    );
    if (comment == null || !context.mounted) return;
    final error = await viewModel.returnToStudent(comment);
    if (!context.mounted) return;
    _finish(context, error, l10n.stepReviewReturned);
  }

  Future<void> _complete(
    BuildContext context,
    StepReviewViewModel viewModel,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.stepReviewCompleteTitle,
      message: l10n.stepReviewCompleteMessage,
      confirmLabel: l10n.stepReviewComplete,
    );
    if (!confirmed || !context.mounted) return;
    final error = await viewModel.complete();
    if (!context.mounted) return;
    _finish(context, error, l10n.stepReviewCompleted);
  }

  Future<void> _addXray(
    BuildContext context,
    StepReviewViewModel viewModel,
    int mediaId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final error = await viewModel.addXray(mediaId);
    messenger.showSnackBar(
      SnackBar(
        content: Text(error?.localizedMessage(l10n) ?? l10n.sensorAttached),
      ),
    );
  }

  void _finish(
    BuildContext context,
    ApiError? error,
    String done, {
    bool close = true,
  }) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error == null ? done : error.localizedMessage(l10n)),
      ),
    );
    if (error != null || !close) return;
    final onDecided = this.onDecided;
    if (onDecided != null) {
      onDecided(context);
    } else {
      Navigator.of(context).maybePop().ignore();
    }
  }
}

/// A number with common grades has its pad in the page, with those grades in the bottom bar.
/// Every other input is small enough for the bar itself. So a normal approval is always two
/// taps without scrolling (US-07, NFR-08).
bool _padInPage(GradingScheme scheme) => quickGrades(scheme).isNotEmpty;

/// The part that stays on screen under the step: the grades of one tap with approve and
/// return while the step waits, "Confirm case complete" once every step is approved,
/// otherwise the step's and the case's status.
class _DecisionPanel extends StatelessWidget {
  const _DecisionPanel({
    required this.state,
    required this.onGrade,
    required this.onRefreshLookups,
    required this.onApprove,
    required this.onReturn,
    required this.onComplete,
  });

  final StepReviewState state;
  final ValueChanged<Grade?> onGrade;
  final VoidCallback onRefreshLookups;
  final VoidCallback onApprove;
  final VoidCallback onReturn;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final review = state.review;
    return BottomActionBar(
      children: review.canDecide
          ? _decide(context)
          : review.canComplete
          ? _completeAction(context)
          : [_status(context)],
    );
  }

  List<Widget> _decide(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final review = state.review;
    final scheme = review.scheme;
    final busy = state.busy;
    return [
      if (scheme != null) ...[
        if (_padInPage(scheme))
          QuickGrades(
            scheme: scheme,
            grade: state.grade,
            onChanged: busy ? null : onGrade,
          )
        else ...[
          if (scheme.type != GradingType.numeric) ...[
            Text(l10n.stepReviewGrade, style: text.titleMedium),
            const SizedBox(height: AppSpacing.xs),
          ],
          _gradeInput(l10n, state, onGrade),
        ],
        if (state.grade == null)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
            child: Text(
              l10n.stepReviewGradeRequired,
              style: text.bodySmall?.copyWith(color: AppColors.outline),
            ),
          ),
      ] else if (review.schemeMissing)
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.stepReviewSchemeMissing,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
            TextButton(
              key: const ValueKey('stepReview.refreshLookups'),
              onPressed: onRefreshLookups,
              child: Text(l10n.stepReviewRefresh),
            ),
          ],
        )
      else
        Text(l10n.stepReviewNoGrade),
      const SizedBox(height: AppSpacing.sm),
      DecisionButtons(
        returnKey: const ValueKey('stepReview.return'),
        returnLabel: l10n.stepReviewReturn,
        onReturn: busy ? null : onReturn,
        approveKey: const ValueKey('stepReview.approve'),
        approveLabel: l10n.stepReviewApprove,
        onApprove: state.canApprove ? onApprove : null,
        busy: busy,
      ),
    ];
  }

  List<Widget> _completeAction(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      Text(l10n.stepReviewReadyToComplete, textAlign: TextAlign.center),
      const SizedBox(height: AppSpacing.sm),
      FilledButton.icon(
        key: const ValueKey('stepReview.complete'),
        icon: state.busy
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.task_alt),
        label: Text(l10n.stepReviewComplete),
        onPressed: state.busy ? null : onComplete,
      ),
    ];
  }

  Widget _status(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final review = state.review;
    final status = review.step!.status;
    final caseStatus = review.caseRecord.status;
    return Wrap(
      key: const ValueKey('stepReview.status'),
      alignment: WrapAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        StatusChip(
          label: _stepStatusName(l10n, status),
          tone: _stepTone(status),
        ),
        if (caseStatus == CaseStatus.completed)
          StatusChip(
            label: l10n.stepReviewCaseCompleted,
            tone: StatusTone.success,
          ),
        if (caseStatus == CaseStatus.cancelled)
          StatusChip(
            label: l10n.stepReviewCaseCancelled,
            tone: StatusTone.neutral,
          ),
      ],
    );
  }
}

/// The input of the step's grade, which stands in the page or in the bottom bar.
Widget _gradeInput(
  AppLocalizations l10n,
  StepReviewState state,
  ValueChanged<Grade?> onGrade,
) => GradeInput(
  key: const ValueKey('stepReview.grade'),
  scheme: state.review.scheme!,
  grade: state.grade,
  label: l10n.stepReviewGrade,
  showQuick: false,
  onChanged: state.busy ? null : onGrade,
);

String _stepStatusName(AppLocalizations l10n, StepStatus status) =>
    switch (status) {
      StepStatus.pending => l10n.stepReviewStatusPending,
      StepStatus.submitted => l10n.stepReviewStatusSubmitted,
      StepStatus.approved => l10n.stepReviewStatusApproved,
      StepStatus.returned => l10n.stepReviewStatusReturned,
      StepStatus.unknown => l10n.stepReviewStatusUnknown,
    };

StatusTone _stepTone(StepStatus status) => switch (status) {
  StepStatus.approved => StatusTone.success,
  StepStatus.returned => StatusTone.warning,
  StepStatus.submitted => StatusTone.info,
  _ => StatusTone.neutral,
};

/// Asks for the return comment. Send stays disabled while the comment is blank, so a
/// return is never sent without one (US-07). Pops the comment, or null on cancel.
class StepReturnCommentDialog extends StatefulWidget {
  const StepReturnCommentDialog({super.key});

  @override
  State<StepReturnCommentDialog> createState() =>
      _StepReturnCommentDialogState();
}

class _StepReturnCommentDialogState extends State<StepReturnCommentDialog> {
  final _comment = TextEditingController();
  bool _touched = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final valid = isReturnCommentValid(_comment.text);
    return AlertDialog(
      title: Text(l10n.stepReviewReturnTitle),
      content: TextField(
        key: const ValueKey('stepReview.returnComment'),
        controller: _comment,
        autofocus: true,
        minLines: 3,
        maxLines: 6,
        maxLength: 1000,
        decoration: InputDecoration(
          labelText: l10n.stepReviewReturnComment,
          helperText: l10n.stepReviewReturnCommentHelp,
          errorText: _touched && !valid
              ? l10n.stepReviewReturnCommentRequired
              : null,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() => _touched = true),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.widgetsCancel),
        ),
        FilledButton(
          key: const ValueKey('stepReview.returnSend'),
          onPressed: valid
              ? () => Navigator.of(context).pop(_comment.text)
              : null,
          child: Text(l10n.stepReviewReturn),
        ),
      ],
    );
  }
}

/// The case, the photos, the student's note, the supervisor's last comment, and the grade:
/// its pad while the step waits, the one given once it is decided.
class _Sections extends StatelessWidget {
  const _Sections({
    required this.state,
    required this.onGrade,
    required this.onXray,
  });

  final StepReviewState state;
  final ValueChanged<Grade?> onGrade;

  /// The supervisor took a sensor image for this patient (SV-16).
  final ValueChanged<int> onXray;

  @override
  Widget build(BuildContext context) {
    final review = state.review;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.outline);
    final step = review.step!;
    final caseRecord = review.caseRecord;
    final submitted = step.submittedAt;
    final format = DateFormat.yMMMd(l10n.localeName).add_Hm();
    final given = review.givenGrade;
    final scheme = review.scheme;
    return ListView(
      key: const ValueKey('stepReview.sections'),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.md,
      ),
      children: [
        Text(
          [
            l10n.stepReviewCase(
              review.caseTypeName ??
                  l10n.stepReviewUnknownCaseType(caseRecord.caseTypeId),
            ),
            if (caseRecord.tooth case final tooth?) l10n.stepReviewTooth(tooth),
          ].join(' · '),
          style: muted,
        ),
        Text(
          [
            l10n.stepReviewFileNo(review.patient.patient.fileNo),
            if (submitted != null)
              l10n.stepReviewSubmittedAt(format.format(submitted.toLocal())),
          ].join(' · '),
          style: muted,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (step.mediaIds.isEmpty)
          Text(l10n.stepReviewNoPhotos, style: muted)
        else
          StepPhotoStrip(mediaIds: step.mediaIds),
        const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
        Text(l10n.stepReviewNote, style: muted),
        if (step.note.trim().isEmpty)
          Text(l10n.stepReviewNoNote, style: muted)
        else
          Text(
            step.note,
            key: const ValueKey('stepReview.note'),
            style: text.bodyLarge,
          ),
        if (step.comment.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          SupervisorNote(
            key: const ValueKey('stepReview.comment'),
            title: l10n.stepReviewLastComment,
            text: step.comment,
          ),
        ],
        if (review.canDecide) ...[
          if (scheme != null && _padInPage(scheme)) ...[
            const SizedBox(height: AppSpacing.md),
            _gradeInput(l10n, state, onGrade),
          ],
          const SizedBox(height: AppSpacing.sm),
          SensorImagesButton(
            key: const ValueKey('stepReview.sensor'),
            supervisor: true,
            enabled: !state.busy,
            patientId: caseRecord.patientId,
            onTaken: onXray,
          ),
        ],
        if (!review.canDecide && given != null) ...[
          const SizedBox(height: AppSpacing.md),
          if (scheme?.type != GradingType.numeric)
            Text(l10n.stepReviewGrade, style: text.titleMedium),
          if (scheme != null)
            GradeInput(
              scheme: scheme,
              grade: given,
              label: l10n.stepReviewGrade,
            )
          else
            Text(given.value ?? given.code),
        ],
      ],
    );
  }
}
