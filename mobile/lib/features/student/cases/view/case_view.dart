import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/case_file.dart';
import '../viewmodel/case_view_model.dart';
import 'case_labels.dart';
import 'step_submit_view.dart';
import 'step_summary.dart';

/// The Case screen (ST-08): the patient with the alert banner, the tooth, the case type and
/// the steps with their status, grade and supervisor. A tap on a step opens it.
class CaseView extends ConsumerWidget {
  const CaseView({super.key, required this.caseId});

  final int caseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = caseViewModelProvider(caseId);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.casesTitle)),
      body: switch (state) {
        AsyncValue(:final value?) => Column(
          children: [
            PatientAlertBanner(alerts: value.patient?.alerts ?? const []),
            Expanded(
              child: RefreshIndicator(
                onRefresh: viewModel.refresh,
                child: _CaseBody(file: value),
              ),
            ),
          ],
        ),
        AsyncValue(:final error?) => ErrorState(
          key: const ValueKey('case.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.casesLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        _ => const LoadingState(),
      },
    );
  }
}

class _CaseBody extends StatelessWidget {
  const _CaseBody({required this.file});

  final CaseFile file;

  void _openStep(BuildContext context, int stepId) =>
      Navigator.of(context)
          .push<void>(
            MaterialPageRoute<void>(
              builder: (_) =>
                  StepSubmitView(caseId: file.caseRecord.id, stepId: stepId),
            ),
          )
          .ignore();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      children: [
        CaseHeader(file: file),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            caseStatusChip(l10n, file.caseRecord.status),
            Text(
              l10n.casesStepsApproved(file.approvedSteps, file.steps.length),
            ),
          ],
        ),
        if (file.waitsForConfirmation)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
            child: Text(l10n.casesReadyToComplete),
          ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.casesStepsTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        if (file.steps.isEmpty) EmptyState(message: l10n.casesNoSteps),
        for (final step in file.steps)
          Card(
            key: ValueKey('case.step.${step.id}'),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              onTap: () => _openStep(context, step.id),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(child: StepSummary(step: step)),
                    // Mirrored in Arabic.
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The patient, the case type, the tooth and the exercise number, on both case screens.
class CaseHeader extends StatelessWidget {
  const CaseHeader({super.key, required this.file});

  final CaseFile file;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final patient = file.patient?.patient;
    final record = file.caseRecord;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (patient == null)
          Text(l10n.casesPatientEnded, style: theme.textTheme.bodySmall)
        else ...[
          Text(patient.fullName, style: theme.textTheme.titleLarge),
          Text(l10n.casesFileNo(patient.fileNo)),
        ],
        Text(
          [
            l10n.caseTypeOf(file),
            if (record.tooth case final tooth?) l10n.casesTooth(tooth),
            l10n.casesExercise(record.exerciseNo),
          ].join(' · '),
        ),
      ],
    );
  }
}
