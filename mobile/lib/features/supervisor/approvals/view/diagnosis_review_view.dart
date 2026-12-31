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
import 'review_teeth_view.dart';
import 'xray_views.dart';

/// The diagnosis review (SV-04): every F1 section read-only (the chart in read mode,
/// X-rays full screen), then approve or return with a required comment (US-13). After a
/// decision the screen closes itself through [onDecided], or pops by default. An approved
/// diagnosis offers "Refer plan items" (SV-05) when [onRefer] is set; approving then keeps
/// the screen open, so the patient is referred at once and not forgotten.
class DiagnosisReviewView extends ConsumerWidget {
  const DiagnosisReviewView({super.key, required this.diagnosisId, this.onDecided, this.onRefer});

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
      appBar: AppBar(
        title: switch (state.value) {
          final value? => AppBarTitle(
            title: l10n.approvalsReviewTitle,
            subtitle: value.review.patient.patient.fullName,
          ),
          null => Text(l10n.approvalsReviewTitle),
        },
      ),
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

  Future<void> _approve(BuildContext context, DiagnosisReviewViewModel viewModel) async {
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

  Future<void> _return(BuildContext context, DiagnosisReviewViewModel viewModel) async {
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
      SnackBar(content: Text(error?.localizedMessage(l10n) ?? l10n.sensorAttached)),
    );
  }

  void _finish(BuildContext context, ApiError? error, String done) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error == null ? done : error.localizedMessage(l10n))));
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
    if (state.review.canDecide) {
      return BottomActionBar(
        children: [
          DecisionButtons(
            returnKey: const ValueKey('review.return'),
            returnLabel: l10n.approvalsReturn,
            onReturn: state.deciding ? null : onReturn,
            approveKey: const ValueKey('review.approve'),
            approveLabel: l10n.approvalsApprove,
            onApprove: state.deciding ? null : onApprove,
            busy: state.deciding,
          ),
        ],
      );
    }
    return BottomActionBar(
      key: const ValueKey('review.status'),
      children: [
        if (canRefer && state.review.hasItemsToRefer) ...[
          Text(l10n.approvalsApprovedReferNow, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            StatusChip(label: _statusName(l10n, status), tone: _statusTone(status)),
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
    );
  }
}

String _statusName(AppLocalizations l10n, DiagnosisStatus status) => switch (status) {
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
          errorText: _touched && !valid ? l10n.approvalsReturnCommentRequired : null,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() => _touched = true),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.widgetsCancel)),
        FilledButton(
          key: const ValueKey('review.returnSend'),
          onPressed: valid ? () => Navigator.of(context).pop(_comment.text) : null,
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
    final muted = Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.outline);
    final hasSoftTissueNotes = diagnosis.softTissueNotes.trim().isNotEmpty;
    return ListView(
      key: const ValueKey('review.sections'),
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      children: [
        Text(
          '${l10n.approvalsReviewFileNo(patient.fileNo)} · '
          '${l10n.approvalsReviewVersion(diagnosis.version)}',
          style: muted,
        ),
        if (submitted != null)
          Text(l10n.approvalsSubmittedAt(format.format(submitted.toLocal())), style: muted),
        if (diagnosis.returnComment.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          SupervisorNote(
            key: const ValueKey('review.previousComment'),
            title: l10n.approvalsReviewPreviousComment,
            text: diagnosis.returnComment,
          ),
        ],
        SectionHeader(title: l10n.approvalsSectionComplaint),
        _Panel(children: [_TextOrNone(diagnosis.chiefComplaint)]),
        SectionHeader(title: l10n.approvalsSectionHistory),
        if (review.history.isEmpty)
          const _Panel(children: [_TextOrNone('')])
        else
          _Fold(
            key: const ValueKey('review.history'),
            shown: [
              for (final row in review.history)
                if (row.answer != noAnswer) _HistoryRow(row: row),
            ],
            all: [for (final row in review.history) _HistoryRow(row: row)],
            nothingShown: l10n.approvalsAllNo,
            showAll: l10n.approvalsShowAnswers(review.history.length),
          ),
        SectionHeader(title: l10n.approvalsSectionChart),
        if (diagnosis.toothFindings.isEmpty)
          Text(l10n.approvalsNoTeeth, style: muted)
        else
          GroupedCard(
            children: [
              for (final MapEntry(key: tooth, value: codes) in review.markedTeeth.entries)
                ItemRow(
                  key: ValueKey('review.tooth.$tooth'),
                  leading: LeadTile(number: tooth, icon: Icons.medical_services_outlined),
                  title: codes.join(l10n.localeName == 'ar' ? '، ' : ', '),
                  lines: [Text(l10n.toothName(tooth))],
                ),
            ],
          ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton(
          key: const ValueKey('review.teeth'),
          onPressed: () => Navigator.of(context)
              .push<void>(
                MaterialPageRoute(
                  builder: (_) => ReviewTeethView(
                    codes: review.lookups.toothCodes,
                    findings: diagnosis.toothFindings,
                  ),
                ),
              )
              .ignore(),
          child: Text(l10n.approvalsShowTeeth),
        ),
        SectionHeader(title: l10n.approvalsSectionSoftTissue),
        if (review.softTissue.isEmpty && !hasSoftTissueNotes)
          const _Panel(children: [_TextOrNone('')])
        else ...[
          if (review.softTissue.isNotEmpty)
            _Fold(
              key: const ValueKey('review.softTissue'),
              shown: [
                for (final row in review.softTissue)
                  if (!row.isNormal || row.note.trim().isNotEmpty) _SoftTissueRow(row: row),
              ],
              all: [for (final row in review.softTissue) _SoftTissueRow(row: row)],
              nothingShown: l10n.approvalsAllNormal,
              showAll: l10n.approvalsShowAreas(review.softTissue.length),
            ),
          if (hasSoftTissueNotes) _Panel(children: [_TextOrNone(diagnosis.softTissueNotes)]),
        ],
        SectionHeader(title: l10n.approvalsSectionIndices),
        _Panel(
          children: [
            PeriodontalIndices(
              key: const ValueKey('review.indices'),
              definitions: review.lookups.indexDefinitions,
              scores: diagnosis.indexScores,
            ),
          ],
        ),
        SectionHeader(title: l10n.approvalsSectionXrays),
        _Panel(
          children: [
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
          ],
        ),
        SectionHeader(title: l10n.approvalsSectionDiagnosis),
        _Panel(children: [_TextOrNone(diagnosis.diagnosisText)]),
        SectionHeader(title: l10n.approvalsSectionPlan),
        if (review.plan.isEmpty)
          const _Panel(children: [_TextOrNone('')])
        else
          GroupedCard(children: [for (final row in review.plan) _PlanRow(row: row)]),
      ],
    );
  }
}

/// The rows that say something, and a button for [all] of them.
class _Fold extends StatefulWidget {
  const _Fold({
    super.key,
    required this.shown,
    required this.all,
    required this.nothingShown,
    required this.showAll,
  });

  final List<Widget> shown;
  final List<Widget> all;

  /// Said in place of [shown] when it is empty.
  final String nothingShown;

  /// The button's text.
  final String showAll;

  @override
  State<_Fold> createState() => _FoldState();
}

class _FoldState extends State<_Fold> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final folded = !_open && widget.shown.length < widget.all.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (folded && widget.shown.isEmpty) Text(widget.nothingShown),
        GroupedCard(children: folded ? widget.shown : widget.all),
        if (folded)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => setState(() => _open = true),
              icon: const Icon(Icons.expand_more),
              label: Text(widget.showAll),
            ),
          ),
      ],
    );
  }
}

/// A tinted card around a section that is not a list.
class _Panel extends StatelessWidget {
  const _Panel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsetsDirectional.zero,
    child: Padding(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    ),
  );
}

/// [text], or "Not filled in" in grey when it is blank.
class _TextOrNone extends StatelessWidget {
  const _TextOrNone(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.trim().isNotEmpty) {
      return Text(text, style: Theme.of(context).textTheme.bodyLarge);
    }
    return Text(
      AppLocalizations.of(context).approvalsNotFilled,
      style: TextStyle(color: Theme.of(context).colorScheme.outline),
    );
  }
}

/// An answer of the medical history; crimson when it is an alert.
class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.row});

  final HistoryRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final answer = switch (row.answer) {
      yesAnswer => l10n.approvalsAnswerYes,
      noAnswer => l10n.approvalsAnswerNo,
      final text => text,
    };
    final shown = row.details.trim().isEmpty ? answer : '$answer: ${row.details}';
    return ListTile(
      key: ValueKey('review.history.${row.itemId}'),
      tileColor: row.isAlert ? AppColors.errorTint : null,
      leading: row.isAlert ? const Icon(Icons.warning_amber_rounded, color: AppColors.error) : null,
      title: Text(row.question ?? l10n.approvalsUnknownItem(row.itemId)),
      subtitle: Text(
        shown,
        style: row.isAlert
            ? const TextStyle(color: AppColors.crimson, fontWeight: FontWeight.w600)
            : null,
      ),
    );
  }
}

class _SoftTissueRow extends StatelessWidget {
  const _SoftTissueRow({required this.row});

  final SoftTissueRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = row.isNormal ? l10n.approvalsSoftTissueNormal : l10n.approvalsSoftTissueAbnormal;
    return ListTile(
      key: ValueKey('review.softTissue.${row.siteId}'),
      title: Text(row.site ?? l10n.approvalsUnknownItem(row.siteId)),
      subtitle: Text(
        row.note.trim().isEmpty ? state : '$state: ${row.note}',
        style: row.isNormal
            ? null
            : const TextStyle(color: AppColors.onWarningTint, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// An item of the treatment plan, with its tooth number at the start when it has one tooth.
class _PlanRow extends StatelessWidget {
  const _PlanRow({required this.row});

  final PlanRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = row.item;
    final tooth = item.teeth.length == 1 ? item.teeth.single : null;
    final teeth = item.teeth.isEmpty
        ? null
        : l10n.approvalsPlanTeeth(item.teeth.join(l10n.localeName == 'ar' ? '، ' : ', '));
    return ItemRow(
      key: ValueKey('review.plan.${item.id}'),
      leading: LeadTile(number: tooth, semanticLabel: teeth, icon: Icons.medical_services_outlined),
      title: row.treatment ?? l10n.approvalsUnknownItem(item.treatmentTypeId),
      lines: [
        if (row.department case final department?) Text(department),
        if (tooth == null && teeth != null) Text(teeth),
        if (item.note.trim().isNotEmpty) Text(item.note),
      ],
    );
  }
}
