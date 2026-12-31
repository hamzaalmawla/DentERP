import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/workcards.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/approvals_queue.dart';
import '../viewmodel/approvals_queue_view_model.dart';
import 'diagnosis_review_view.dart';

/// The approvals queue (SV-04, SV-07): the diagnoses and steps waiting for me, oldest
/// first, filtered by type and by clinic. A diagnosis opens its review; a step opens
/// through [onOpenStep] (the step review), and is not tappable without it.
class ApprovalsQueueView extends ConsumerWidget {
  const ApprovalsQueueView({
    super.key,
    this.initialType,
    this.onOpenDiagnosis,
    this.onOpenStep,
  });

  /// The type shown first (the home's diagnoses or steps row); null shows both.
  final ApprovalItemType? initialType;

  /// Opens the review of diagnosis `id`; by default it is pushed on this navigator.
  /// The queue loads again when the returned future completes.
  final Future<void> Function(BuildContext context, int id)? onOpenDiagnosis;

  /// Opens the review of a step.
  final Future<void> Function(BuildContext context, ApprovalItem step)?
  onOpenStep;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = approvalsQueueViewModelProvider(initialType);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.approvalsTitle)),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('approvals.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.approvalsLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        AsyncValue(:final value?) => RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: _QueueList(
            queue: value,
            onType: viewModel.selectType,
            onClinic: viewModel.selectClinic,
            onOpen: (item) => _open(context, item, viewModel),
          ),
        ),
        _ => const LoadingState(),
      },
    );
  }

  /// The callback that opens [item], or null when it cannot be opened here.
  Future<void> Function()? _open(
    BuildContext context,
    ApprovalItem item,
    ApprovalsQueueViewModel viewModel,
  ) {
    final Future<void> Function(BuildContext)? open = switch (item.type) {
      ApprovalItemType.diagnosis => (c) => (onOpenDiagnosis ?? _pushReview)(
        c,
        item.id,
      ),
      ApprovalItemType.step when onOpenStep != null => (c) => onOpenStep!(
        c,
        item,
      ),
      _ => null,
    };
    if (open == null) return null;
    return () async {
      await open(context);
      await viewModel.refresh();
    };
  }

  static Future<void> _pushReview(BuildContext context, int id) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => DiagnosisReviewView(diagnosisId: id)),
      );
}

class _QueueList extends StatelessWidget {
  const _QueueList({
    required this.queue,
    required this.onType,
    required this.onClinic,
    required this.onOpen,
  });

  final ApprovalsQueue queue;
  final ValueChanged<ApprovalItemType?> onType;
  final ValueChanged<int?> onClinic;
  final Future<void> Function()? Function(ApprovalItem item) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (queue.items.isEmpty) {
      return ListView(
        children: [
          EmptyState(
            key: const ValueKey('approvals.empty'),
            message: l10n.approvalsEmpty,
            icon: Icons.task_alt,
          ),
        ],
      );
    }
    final visible = queue.visible;
    final clinics = {for (final clinic in queue.clinics) clinic.id: clinic};
    return ListView(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: SegmentedButton<ApprovalItemType?>(
            key: const ValueKey('approvals.type'),
            segments: [
              ButtonSegment(value: null, label: Text(l10n.approvalsFilterAll)),
              ButtonSegment(
                value: ApprovalItemType.diagnosis,
                label: Text(l10n.approvalsFilterDiagnoses),
              ),
              ButtonSegment(
                value: ApprovalItemType.step,
                label: Text(l10n.approvalsFilterSteps),
              ),
            ],
            selected: {queue.type},
            showSelectedIcon: false,
            onSelectionChanged: (s) => onType(s.first),
          ),
        ),
        if (queue.clinics.length > 1)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
          ),
          child: Row(
            children: [
              ChoiceChip(
                key: const ValueKey('approvals.clinic.all'),
                label: Text(l10n.approvalsAllClinics),
                selected: queue.clinicId == null,
                onSelected: (_) => onClinic(null),
              ),
              for (final clinic in queue.clinics)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: AppSpacing.xs,
                  ),
                  child: ChoiceChip(
                    key: ValueKey('approvals.clinic.${clinic.id}'),
                    label: Text(
                      l10n.approvalsClinicChip(clinic.label, clinic.waiting),
                    ),
                    selected: queue.clinicId == clinic.id,
                    onSelected: (_) => onClinic(clinic.id),
                  ),
                ),
            ],
          ),
        ),
        if (visible.isEmpty)
          EmptyState(
            key: const ValueKey('approvals.filteredEmpty'),
            message: l10n.approvalsFilteredEmpty,
            icon: Icons.filter_alt_off_outlined,
          )
        else
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: GroupedCard(
              children: [
                for (final item in visible)
                  _ApprovalRow(
                    item: item,
                    clinic: clinics[item.clinicId],
                    showClinic: clinics.length != 1,
                    onTap: onOpen(item),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A diagnosis or step that waits: whose it is, what it is, who sent it and when.
class _ApprovalRow extends StatelessWidget {
  const _ApprovalRow({
    required this.item,
    required this.clinic,
    required this.showClinic,
    this.onTap,
  });

  final ApprovalItem item;
  final QueueClinic? clinic;

  /// Not needed while everything is from one clinic.
  final bool showClinic;
  final Future<void> Function()? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDiagnosis = item.type == ApprovalItemType.diagnosis;
    final stepName =
        (l10n.localeName == 'en' ? item.stepNameEn : item.stepNameAr).trim();
    final what = isDiagnosis
        ? l10n.approvalsDiagnosisItem
        : l10n.approvalsStepItem(item.stepOrder ?? 0, stepName);
    final patientName = item.patientName.trim();
    final patient = patientName.isEmpty
        ? l10n.approvalsPatientNo(item.patientId)
        : l10n.approvalsPatient(patientName, item.patientFileNo.trim());
    final studentName = _studentName(l10n.localeName);
    final submitted = item.submittedAt;
    final onTap = this.onTap;
    return ItemRow(
      key: ValueKey('approvals.item.${item.type.json}.${item.id}'),
      leading: LeadTile(
        icon: isDiagnosis
            ? Icons.assignment_outlined
            : Icons.fact_check_outlined,
      ),
      title: patient,
      lines: [
        Text(what, style: const TextStyle(color: AppColors.onSurface)),
        if (studentName.isNotEmpty) Text(l10n.approvalsStudent(studentName)),
        if (showClinic) Text(clinic?.label ?? l10n.approvalsClinicNo(item.clinicId)),
        if (submitted != null)
          Text(
            l10n.approvalsSubmittedAt(
              DateFormat.yMMMd(l10n.localeName)
                  .add_Hm()
                  .format(submitted.toLocal()),
            ),
          ),
      ],
      onTap: onTap == null ? null : () => onTap().ignore(),
    );
  }

  /// The student's name in the app's language, or in the other one when it is empty.
  String _studentName(String localeName) {
    final arabic = item.studentNameAr.trim();
    final english = item.studentNameEn.trim();
    final first = localeName == 'en' ? english : arabic;
    return first.isNotEmpty ? first : (localeName == 'en' ? arabic : english);
  }
}
