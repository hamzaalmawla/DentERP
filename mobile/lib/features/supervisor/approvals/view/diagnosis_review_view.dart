import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/clinical/clinical.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../sensor/view/sensor_images_view.dart';
import '../model/diagnosis_review.dart';
import '../viewmodel/diagnosis_review_view_model.dart';
import 'xray_views.dart';

/// The diagnosis review (SV-04): every F1 section read-only (the chart in read mode,
/// X-rays full screen), then approve or return with a required comment (US-13). After a
/// decision the screen closes itself through [onDecided], or pops by default. An approved
/// diagnosis offers "Refer plan items" (SV-05) when [onRefer] is set; approving then keeps
/// the screen open, so the patient is referred at once and not forgotten.
class DiagnosisReviewView extends ConsumerWidget {
  const DiagnosisReviewView({
    super.key,
    required this.diagnosisId,
    this.onDecided,
    this.onRefer,
  });

  final int diagnosisId;

  /// Called after a return went through, or an approve without [onRefer].
  final void Function(BuildContext context)? onDecided;

  /// Opens New referral for the plan items of this diagnosis, once it is approved.
  final void Function(BuildContext context)? onRefer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = diagnosisReviewViewModelProvider(diagnosisId);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.approvalsReviewTitle)),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('review.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.approvalsReviewLoadFailed,
          onRetry: viewModel.retry,
        ),
        AsyncValue(:final value?) => Column(
          children: [
            PatientAlertBanner(alerts: value.review.patient.alerts),
            Expanded(
              child: _Sections(
                state: value,
                onXray: (mediaId) => _addXray(context, viewModel, mediaId),
              ),
            ),
          ],
        ),
        _ => const LoadingState(),
      },
      bottomNavigationBar: switch (state) {
        AsyncData(:final value) => _DecisionBar(
          state: value,
          onApprove: () => _approve(context, viewModel),
          onReturn: () => _return(context, viewModel),
          onRefer: onRefer == null ? null : () => onRefer!(context),
        ),
        _ => null,
      },
    );
  }

  Future<void> _approve(
    BuildContext context,
    DiagnosisReviewViewModel viewModel,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.approvalsApproveTitle,
      message: l10n.approvalsApproveMessage,
      confirmLabel: l10n.approvalsApprove,
    );
    if (!confirmed || !context.mounted) return;
    final error = await viewModel.approve();
    if (!context.mounted) return;
    // Success is told next to the refer button: a snack bar would cover it.
    if (onRefer != null && error == null) return;
    _finish(context, error, l10n.approvalsApproved);
  }

  Future<void> _return(
    BuildContext context,
    DiagnosisReviewViewModel viewModel,
  ) async {
    final l10n = AppLocalizations.of(context);
    final comment = await showDialog<String>(
      context: context,
      builder: (_) => const ReturnCommentDialog(),
    );
    if (comment == null || !context.mounted) return;
    final error = await viewModel.returnToStudent(comment);
    if (!context.mounted) return;
    _finish(context, error, l10n.approvalsReturned);
  }

  Future<void> _addXray(
    BuildContext context,
    DiagnosisReviewViewModel viewModel,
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

  void _finish(BuildContext context, ApiError? error, String done) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error == null ? done : error.localizedMessage(l10n)),
      ),
    );
    if (error != null) return;
    final onDecided = this.onDecided;
    if (onDecided != null) {
      onDecided(context);
    } else {
      Navigator.of(context).maybePop().ignore();
    }
  }
}

/// Approve and return while the diagnosis is submitted; its status otherwise, with
/// "Refer plan items" once it is approved and [onRefer] is set.
class _DecisionBar extends StatelessWidget {
  const _DecisionBar({
    required this.state,
    required this.onApprove,
    required this.onReturn,
    this.onRefer,
  });

  final DiagnosisReviewState state;
  final VoidCallback onApprove;
  final VoidCallback onReturn;
  final VoidCallback? onRefer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = state.review.diagnosis.status;
    final canRefer = status == DiagnosisStatus.approved && onRefer != null;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: state.review.canDecide
            ? Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('review.return'),
                      icon: const Icon(Icons.undo),
                      label: Text(l10n.approvalsReturn),
                      onPressed: state.deciding ? null : onReturn,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton.icon(
                      key: const ValueKey('review.approve'),
                      icon: state.deciding
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: Text(l10n.approvalsApprove),
                      onPressed: state.deciding ? null : onApprove,
                    ),
                  ),
                ],
              )
            : Column(
                key: const ValueKey('review.status'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (canRefer && state.review.hasItemsToRefer) ...[
                    Text(
                      l10n.approvalsApprovedReferNow,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      StatusChip(
                        label: _statusName(l10n, status),
                        tone: _statusTone(status),
                      ),
                      if (canRefer) ...[
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: FilledButton.icon(
                            key: const ValueKey('review.refer'),
                            icon: const Icon(Icons.swap_horiz),
                            label: Text(l10n.approvalsReferPlanItems),
                            onPressed: onRefer,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

String _statusName(AppLocalizations l10n, DiagnosisStatus status) =>
    switch (status) {
      DiagnosisStatus.draft => l10n.approvalsStatusDraft,
      DiagnosisStatus.submitted => l10n.approvalsStatusSubmitted,
      DiagnosisStatus.approved => l10n.approvalsStatusApproved,
      DiagnosisStatus.returned => l10n.approvalsStatusReturned,
      DiagnosisStatus.unknown => l10n.approvalsStatusUnknown,
    };

StatusTone _statusTone(DiagnosisStatus status) => switch (status) {
  DiagnosisStatus.approved => StatusTone.success,
  DiagnosisStatus.returned => StatusTone.warning,
  DiagnosisStatus.submitted => StatusTone.info,
  _ => StatusTone.neutral,
};

/// Asks for the return comment. Send stays disabled while the comment is blank, so a
/// return is never sent without one (US-13). Pops the comment, or null on cancel.
class ReturnCommentDialog extends StatefulWidget {
  const ReturnCommentDialog({super.key});

  @override
  State<ReturnCommentDialog> createState() => _ReturnCommentDialogState();
}

class _ReturnCommentDialogState extends State<ReturnCommentDialog> {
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
      title: Text(l10n.approvalsReturnTitle),
      content: TextField(
        key: const ValueKey('review.returnComment'),
        controller: _comment,
        autofocus: true,
        minLines: 3,
        maxLines: 6,
        maxLength: 1000,
        decoration: InputDecoration(
          labelText: l10n.approvalsReturnComment,
          helperText: l10n.approvalsReturnCommentHelp,
          errorText: _touched && !valid
              ? l10n.approvalsReturnCommentRequired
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
          key: const ValueKey('review.returnSend'),
          onPressed: valid
              ? () => Navigator.of(context).pop(_comment.text)
              : null,
          child: Text(l10n.approvalsReturn),
        ),
      ],
    );
  }
}

/// Every F1 section, read-only, in the paper form's order.
class _Sections extends StatelessWidget {
  const _Sections({required this.state, required this.onXray});

  final DiagnosisReviewState state;

  /// The supervisor took a sensor image for this patient (SV-16).
  final ValueChanged<int> onXray;

  @override
  Widget build(BuildContext context) {
    final review = state.review;
    final l10n = AppLocalizations.of(context);
    final diagnosis = review.diagnosis;
    final patient = review.patient.patient;
    final submitted = diagnosis.submittedAt;
    final format = DateFormat.yMMMd(l10n.localeName).add_Hm();
    return ListView(
      key: const ValueKey('review.sections'),
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      children: [
        Text(patient.fullName, style: Theme.of(context).textTheme.titleLarge),
        Text(l10n.approvalsReviewFileNo(patient.fileNo)),
        Text(l10n.approvalsReviewVersion(diagnosis.version)),
        if (submitted != null)
          Text(l10n.approvalsSubmittedAt(format.format(submitted.toLocal()))),
        if (diagnosis.returnComment.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Card(
            key: const ValueKey('review.previousComment'),
            margin: EdgeInsetsDirectional.zero,
            child: ListTile(
              leading: const Icon(Icons.comment_outlined),
              title: Text(l10n.approvalsReviewPreviousComment),
              subtitle: Text(diagnosis.returnComment),
            ),
          ),
        ],
        _Heading(l10n.approvalsSectionComplaint),
        _TextOrNone(diagnosis.chiefComplaint),
        _Heading(l10n.approvalsSectionHistory),
        if (review.history.isEmpty) const _TextOrNone(''),
        for (final row in review.history) _HistoryTile(row: row),
        _Heading(l10n.approvalsSectionChart),
        DentalChart(
          key: const ValueKey('review.chart'),
          codes: review.lookups.toothCodes,
          findings: diagnosis.toothFindings,
        ),
        _Heading(l10n.approvalsSectionSoftTissue),
        if (review.softTissue.isEmpty) const _TextOrNone(''),
        for (final row in review.softTissue) _SoftTissueTile(row: row),
        if (diagnosis.softTissueNotes.trim().isNotEmpty)
          Text(diagnosis.softTissueNotes),
        _Heading(l10n.approvalsSectionIndices),
        PeriodontalIndices(
          key: const ValueKey('review.indices'),
          definitions: review.lookups.indexDefinitions,
          scores: diagnosis.indexScores,
        ),
        _Heading(l10n.approvalsSectionXrays),
        _TextOrNone(diagnosis.xrayFindings),
        if (diagnosis.xrayMediaIds.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          XrayStrip(mediaIds: diagnosis.xrayMediaIds),
        ],
        if (review.canDecide) ...[
          const SizedBox(height: AppSpacing.sm),
          SensorImagesButton(
            key: const ValueKey('review.sensor'),
            supervisor: true,
            enabled: !state.deciding,
            patientId: diagnosis.patientId,
            onTaken: onXray,
          ),
        ],
        _Heading(l10n.approvalsSectionDiagnosis),
        _TextOrNone(diagnosis.diagnosisText),
        _Heading(l10n.approvalsSectionPlan),
        if (review.plan.isEmpty) const _TextOrNone(''),
        for (final row in review.plan) _PlanTile(row: row),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      top: AppSpacing.lg,
      bottom: AppSpacing.xs,
    ),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// [text], or "Not filled in" in grey when it is blank.
class _TextOrNone extends StatelessWidget {
  const _TextOrNone(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.trim().isNotEmpty) return Text(text);
    return Text(
      AppLocalizations.of(context).approvalsNotFilled,
      style: TextStyle(color: Theme.of(context).colorScheme.outline),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.row});

  final HistoryRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final answer = switch (row.answer) {
      yesAnswer => l10n.approvalsAnswerYes,
      noAnswer => l10n.approvalsAnswerNo,
      final text => text,
    };
    final shown = row.details.trim().isEmpty
        ? answer
        : '$answer: ${row.details}';
    return ListTile(
      key: ValueKey('review.history.${row.itemId}'),
      contentPadding: EdgeInsetsDirectional.zero,
      dense: true,
      leading: row.isAlert
          ? Icon(Icons.warning_amber_rounded, color: scheme.error)
          : null,
      title: Text(row.question ?? l10n.approvalsUnknownItem(row.itemId)),
      subtitle: Text(
        shown,
        style: row.isAlert
            ? TextStyle(color: scheme.error, fontWeight: FontWeight.bold)
            : null,
      ),
    );
  }
}

class _SoftTissueTile extends StatelessWidget {
  const _SoftTissueTile({required this.row});

  final SoftTissueRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = row.isNormal
        ? l10n.approvalsSoftTissueNormal
        : l10n.approvalsSoftTissueAbnormal;
    return ListTile(
      key: ValueKey('review.softTissue.${row.siteId}'),
      contentPadding: EdgeInsetsDirectional.zero,
      dense: true,
      title: Text(row.site ?? l10n.approvalsUnknownItem(row.siteId)),
      subtitle: Text(row.note.trim().isEmpty ? state : '$state: ${row.note}'),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({required this.row});

  final PlanRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = row.item;
    final lines = [
      if (row.department != null) row.department!,
      if (item.teeth.isNotEmpty)
        l10n.approvalsPlanTeeth(
          item.teeth.join(l10n.localeName == 'ar' ? '، ' : ', '),
        ),
      if (item.note.trim().isNotEmpty) item.note,
    ];
    return ListTile(
      key: ValueKey('review.plan.${item.id}'),
      contentPadding: EdgeInsetsDirectional.zero,
      dense: true,
      leading: const Icon(Icons.medical_services_outlined),
      title: Text(
        row.treatment ?? l10n.approvalsUnknownItem(item.treatmentTypeId),
      ),
      subtitle: lines.isEmpty ? null : Text(lines.join('\n')),
    );
  }
}
