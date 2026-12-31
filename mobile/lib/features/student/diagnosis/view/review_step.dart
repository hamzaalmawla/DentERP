import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/clinical/clinical.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/diagnosis_checks.dart';
import '../model/wizard_step.dart';
import '../viewmodel/diagnosis_providers.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';
import 'exam_widgets.dart';
import 'step_widgets.dart';
import 'wizard_labels.dart';

/// The checklist of the diagnosis: a row for each part with what it holds, and one button
/// for what comes next. When every part is done, the supervisor it is sent to (ST-06).
class ReviewStep extends ConsumerWidget {
  const ReviewStep({
    super.key,
    required this.state,
    required this.viewModel,
    required this.onSubmit,
  });

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final next = state.nextPart;
    return PartPage(
      actions: [
        if (next != null)
          FilledButton(
            key: const ValueKey('diagnosis.continue'),
            onPressed: () => viewModel.goTo(next),
            child: Text(
              WizardStep.parts.any(state.isFilled)
                  ? l10n.diagnosisContinue(l10n.wizardStepName(next))
                  : l10n.diagnosisStart,
            ),
          )
        else
          FilledButton.icon(
            key: const ValueKey('diagnosis.submit'),
            // With no supervisor listed there is nobody to send it to.
            onPressed:
                !state.submitting &&
                    (ref
                            .watch(diagnosisSupervisorsProvider(state.form.diagnosisId))
                            .value
                            ?.isNotEmpty ??
                        false)
                ? onSubmit
                : null,
            icon: state.submitting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send_outlined),
            label: Text(l10n.diagnosisSubmit),
          ),
      ],
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final part in WizardStep.parts)
              ProblemAnchor(
                active: _problems(part).isNotEmpty,
                child: _PartRow(
                  part: part,
                  summary: _summary(l10n, part),
                  problems: _problems(part),
                  isFilled: state.isFilled(part) && state.isDone(part),
                  isNext: part == next,
                  onTap: () => viewModel.goTo(part),
                ),
              ),
            if (next == null)
              ProblemAnchor(
                active: state.shownProblemsOf(WizardStep.review).isNotEmpty,
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StepHeading(l10n.diagnosisSupervisorHeading),
                      for (final problem in state.shownProblemsOf(WizardStep.review))
                        ProblemText(problem),
                      _SupervisorChoice(state: state, viewModel: viewModel),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// What is missing in [part], once the student was there; an X-ray that waits at once.
  Set<DiagnosisProblem> _problems(WizardStep part) => {
    for (final problem in state.problemsOf(part))
      if (!problem.blocksNext || state.checked.contains(part)) problem,
  };

  /// What [step] holds, in a line or a few; empty when nothing was filled in.
  String _summary(AppLocalizations l10n, WizardStep step) {
    final form = state.form;
    final lookups = state.lookups;
    switch (step) {
      case WizardStep.complaint:
        return form.chiefComplaint.trim();
      case WizardStep.history:
        return form.medicalHistory.isEmpty ? '' : l10n.diagnosisReviewAlerts(state.alerts.length);
      case WizardStep.chart:
        final teeth = {for (final finding in form.toothFindings) finding.tooth};
        return teeth.isEmpty ? '' : l10n.diagnosisReviewTeeth(teeth.length);
      case WizardStep.softTissue:
        return form.softTissueFindings.isEmpty
            ? ''
            : l10n.diagnosisReviewFindings(
                form.softTissueFindings.where((f) => !f.isNormal).length,
              );
      case WizardStep.indices:
        return [
          for (final kind in indexKindsOf(lookups.indexDefinitions))
            if (periodontalIndex(lookups.indexDefinitions, form.indexScores, kind)
                case final value?)
              l10n.clinicalIndexValue(l10n.indexKindName(kind), formatIndex(value)),
        ].join('\n');
      case WizardStep.xrays:
        final images = form.xrayMediaIds.length + state.queued.length;
        return [
          if (images > 0) l10n.diagnosisReviewXrays(images),
          if (form.xrayFindings.trim().isNotEmpty) form.xrayFindings.trim(),
        ].join('\n');
      case WizardStep.diagnosis:
        final names = {for (final t in lookups.treatmentTypes) t.id: t.name};
        return [
          if (form.diagnosisText.trim().isNotEmpty) form.diagnosisText.trim(),
          for (final item in form.planItems)
            [
              names[item.treatmentTypeId] ?? l10n.diagnosisPlanUnknown(item.treatmentTypeId),
              if (item.teeth?.isNotEmpty ?? false) l10n.teethList(item.teeth!),
            ].join(' · '),
        ].join('\n');
      case WizardStep.review:
        return '';
    }
  }
}

/// One part: a green tick when it is done, blue for the one that comes next.
class _PartRow extends StatelessWidget {
  const _PartRow({
    required this.part,
    required this.summary,
    required this.problems,
    required this.isFilled,
    required this.isNext,
    required this.onTap,
  });

  final WizardStep part;
  final String summary;
  final Set<DiagnosisProblem> problems;
  final bool isFilled;
  final bool isNext;
  final VoidCallback onTap;

  static const double _circle = 32;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final (background, foreground) = problems.isNotEmpty
        ? (AppColors.errorTint, AppColors.error)
        : isFilled
        ? (AppColors.successTint, AppColors.onSuccessTint)
        : isNext
        ? (AppColors.primary, AppColors.onPrimary)
        : (AppColors.fill, AppColors.outline);
    return Material(
      color: isNext ? AppColors.fill : Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radius),
      clipBehavior: Clip.antiAlias,
      child: ItemRow(
        key: ValueKey('diagnosis.review.${part.name}'),
        leading: Container(
          width: _circle,
          height: _circle,
          alignment: AlignmentDirectional.center,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          child: problems.isNotEmpty
              ? Icon(Icons.priority_high, size: 18, color: foreground)
              : isFilled
              ? Icon(Icons.check, size: 20, color: foreground)
              : Text('${part.number}', style: text.labelLarge?.copyWith(color: foreground)),
        ),
        title: l10n.wizardStepName(part),
        lines: [
          if (summary.isNotEmpty)
            Text(summary, maxLines: 3, overflow: TextOverflow.ellipsis)
          else if (part.isOptional && problems.isEmpty)
            Text(l10n.diagnosisOptional),
          for (final problem in problems)
            Text(
              l10n.diagnosisProblemText(problem),
              style: const TextStyle(color: AppColors.error),
            ),
        ],
        onTap: onTap,
      ),
    );
  }
}

class _SupervisorChoice extends ConsumerWidget {
  const _SupervisorChoice({required this.state, required this.viewModel});

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = diagnosisSupervisorsProvider(state.form.diagnosisId);
    return switch (ref.watch(provider)) {
      AsyncError(:final error) => Column(
        key: const ValueKey('diagnosis.supervisors.error'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(error is ApiError ? error.localizedMessage(l10n) : l10n.diagnosisSupervisorFailed),
          TextButton.icon(
            key: const ValueKey('diagnosis.supervisors.retry'),
            onPressed: () => ref.invalidate(provider),
            icon: const Icon(Icons.refresh),
            label: Text(l10n.widgetsRetry),
          ),
        ],
      ),
      AsyncData(value: final supervisors) =>
        supervisors.isEmpty
            ? Text(l10n.diagnosisSupervisorNone, key: const ValueKey('diagnosis.supervisors.none'))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StepHint(l10n.diagnosisSupervisorHint),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final supervisor in supervisors)
                        ChoiceChip(
                          key: ValueKey('diagnosis.supervisor.${supervisor.id}'),
                          label: Text(l10n.supervisorName(supervisor)),
                          selected: supervisor.id == state.form.supervisorId,
                          onSelected: (_) => viewModel.chooseSupervisor(supervisor.id),
                        ),
                    ],
                  ),
                ],
              ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}
