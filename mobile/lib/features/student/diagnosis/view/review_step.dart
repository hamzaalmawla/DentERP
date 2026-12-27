import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/clinical/clinical.dart';
import '../model/diagnosis_checks.dart';
import '../model/wizard_step.dart';
import '../viewmodel/diagnosis_providers.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';
import 'step_widgets.dart';
import 'wizard_labels.dart';

/// Step 8: a line per step with what it holds or what is missing, and the supervisor the
/// diagnosis is sent to (ST-06).
class ReviewStep extends StatelessWidget {
  const ReviewStep({super.key, required this.state, required this.viewModel});

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StepBody(
      children: [
        StepHint(l10n.diagnosisReviewHint),
        for (final step in WizardStep.values)
          if (!step.isLast)
            ProblemAnchor(
              active: state.problemsOf(step).isNotEmpty,
              child: _StepLine(
                step: step,
                summary: _summary(l10n, step),
                problems: state.problemsOf(step),
                onTap: () => viewModel.goTo(step),
              ),
            ),
        ProblemAnchor(
          active: state.shownProblemsOf(WizardStep.review).isNotEmpty,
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
      ],
    );
  }

  /// What [step] holds, in a line or a few; empty when nothing was filled in.
  String _summary(AppLocalizations l10n, WizardStep step) {
    final form = state.form;
    final lookups = state.lookups;
    switch (step) {
      case WizardStep.complaint:
        return form.chiefComplaint.trim();
      case WizardStep.history:
        return form.medicalHistory.isEmpty
            ? ''
            : l10n.diagnosisReviewAlerts(state.alerts.length);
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
            if (periodontalIndex(
                  lookups.indexDefinitions,
                  form.indexScores,
                  kind,
                )
                case final value?)
              l10n.clinicalIndexValue(
                l10n.indexKindName(kind),
                formatIndex(value),
              ),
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
              names[item.treatmentTypeId] ??
                  l10n.diagnosisPlanUnknown(item.treatmentTypeId),
              if (item.teeth?.isNotEmpty ?? false) l10n.teethList(item.teeth!),
            ].join(' · '),
        ].join('\n');
      case WizardStep.review:
        return '';
    }
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({
    required this.step,
    required this.summary,
    required this.problems,
    required this.onTap,
  });

  final WizardStep step;
  final String summary;
  final Set<DiagnosisProblem> problems;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    // A step may stay empty: then it is neither wrong nor done.
    final (icon, color) = problems.isNotEmpty
        ? (Icons.error_outline, scheme.error)
        : summary.isEmpty
        ? (Icons.remove_circle_outline, scheme.outline)
        : (Icons.check_circle_outline, scheme.primary);
    return ListTile(
      key: ValueKey('diagnosis.review.${step.name}'),
      contentPadding: EdgeInsetsDirectional.zero,
      onTap: onTap,
      leading: Icon(icon, color: color),
      title: Text(l10n.wizardStepName(step)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (summary.isNotEmpty)
            Text(summary)
          else if (problems.isEmpty)
            Text(l10n.diagnosisReviewEmpty),
          for (final problem in problems)
            Text(
              l10n.diagnosisProblemText(problem),
              style: TextStyle(color: scheme.error),
            ),
        ],
      ),
      trailing: const Icon(Icons.edit_outlined),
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
          Text(
            error is ApiError
                ? error.localizedMessage(l10n)
                : l10n.diagnosisSupervisorFailed,
          ),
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
            ? Text(
                l10n.diagnosisSupervisorNone,
                key: const ValueKey('diagnosis.supervisors.none'),
              )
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
                          key: ValueKey(
                            'diagnosis.supervisor.${supervisor.id}',
                          ),
                          label: Text(l10n.supervisorName(supervisor)),
                          selected: supervisor.id == state.form.supervisorId,
                          onSelected: (_) =>
                              viewModel.chooseSupervisor(supervisor.id),
                        ),
                    ],
                  ),
                ],
              ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}
