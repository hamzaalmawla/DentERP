import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/workcards.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/case_file.dart';
import '../viewmodel/case_view_model.dart';
import 'case_labels.dart';
import 'step_row.dart';
import 'step_submit_view.dart';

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
    final file = state.value;
    return Scaffold(
      appBar: AppBar(title: CaseTitle(file: file)),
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
      bottomNavigationBar: switch (file?.nextStep) {
        final step? => _NextStepBar(
          step: step,
          onPressed: () => _openStep(context, caseId, step.id),
        ),
        null => null,
      },
    );
  }
}

void _openStep(BuildContext context, int caseId, int stepId) => Navigator.of(context)
    .push<void>(
      MaterialPageRoute<void>(
        builder: (_) => StepSubmitView(caseId: caseId, stepId: stepId),
      ),
    )
    .ignore();

class _CaseBody extends StatelessWidget {
  const _CaseBody({required this.file});

  final CaseFile file;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final next = file.nextStep;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      children: [
        CaseHeader(file: file, status: caseStatusChip(l10n, file.caseRecord.status)),
        if (file.waitsForConfirmation)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
            child: Text(l10n.casesReadyToComplete),
          ),
        SectionHeader(
          title: l10n.casesStepsTitle,
          note: file.steps.isEmpty
              ? null
              : l10n.casesStepsApproved(file.approvedSteps, file.steps.length),
        ),
        if (file.steps.isEmpty)
          EmptyState(message: l10n.casesNoSteps)
        else ...[
          StepProgress(steps: file.steps),
          const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
          GroupedCard(
            children: [
              for (final step in file.steps)
                StepRow(
                  key: ValueKey('case.step.${step.id}'),
                  step: step,
                  isNext: step.id == next?.id,
                  onTap: () => _openStep(context, file.caseRecord.id, step.id),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The step to do now as one button: crimson to fix a returned step, blue for the next one.
class _NextStepBar extends StatelessWidget {
  const _NextStepBar({required this.step, required this.onPressed});

  final CaseStep step;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final returned = step.status == StepStatus.returned;
    return BottomActionBar(
      children: [
        FilledButton.icon(
          key: const ValueKey('case.next'),
          style: returned
              ? FilledButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: AppColors.onError,
                )
              : null,
          onPressed: onPressed,
          icon: Icon(returned ? Icons.undo : Icons.edit_outlined),
          label: Text(
            returned ? l10n.casesFixStep(step.order) : l10n.casesOpenStep(step.order),
          ),
        ),
      ],
    );
  }
}

/// The header of both case screens: the patient, the file number and the tooth, or the
/// screen's name while they are not known.
class CaseTitle extends StatelessWidget {
  const CaseTitle({super.key, required this.file});

  final CaseFile? file;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final file = this.file;
    if (file == null) return Text(l10n.casesTitle);
    final title = file.patient?.patient.fullName ?? l10n.casesTitle;
    final subtitle = l10n.caseSubtitle(file);
    return subtitle.isEmpty ? Text(title) : AppBarTitle(title: title, subtitle: subtitle);
  }
}

/// The case type and the exercise number, with the case's [status] if given, on both case
/// screens.
class CaseHeader extends StatelessWidget {
  const CaseHeader({super.key, required this.file, this.status});

  final CaseFile file;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${l10n.caseTypeOf(file)} · ${l10n.casesExercise(file.caseRecord.exerciseNo)}',
                style: text.bodyLarge,
              ),
            ),
            if (status case final status?) ...[const SizedBox(width: AppSpacing.sm), status],
          ],
        ),
        if (file.patient == null)
          Text(
            l10n.casesPatientEnded,
            style: text.bodyMedium?.copyWith(color: AppColors.outline),
          ),
      ],
    );
  }
}
