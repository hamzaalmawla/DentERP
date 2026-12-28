import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import '../model/diagnosis_checks.dart';
import '../model/diagnosis_form.dart';
import '../model/wizard_step.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';
import 'step_widgets.dart';

/// Step 2: the medical history questions of the lookups. The alert questions are marked in
/// red (US-12); a yes / no question needs an answer.
class HistoryStep extends StatelessWidget {
  const HistoryStep({super.key, required this.state, required this.viewModel});

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final problems = state.shownProblemsOf(WizardStep.history);
    final unanswered = problems.isEmpty
        ? const <int>{}
        : unansweredQuestions(state.form, state.lookups);
    return StepBody(
      children: [
        StepHint(l10n.diagnosisHistoryHint),
        for (final problem in problems) ProblemText(problem),
        for (final item in state.lookups.medicalHistoryItems)
          ProblemAnchor(
            active: unanswered.contains(item.id),
            child: _QuestionCard(
              key: ValueKey('diagnosis.question.${item.id}'),
              item: item,
              form: state.form,
              missing: unanswered.contains(item.id),
              viewModel: viewModel,
            ),
          ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    super.key,
    required this.item,
    required this.form,
    required this.missing,
    required this.viewModel,
  });

  final MedicalHistoryItem item;
  final DiagnosisForm form;
  final bool missing;
  final DiagnosisWizardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final answer = form.answerOf(item.id);
    final isAlert = isMedicalAlert(form, item);
    return Card(
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      color: isAlert ? scheme.errorContainer : null,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (item.isAlert)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: AppSpacing.sm,
                    ),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      key: ValueKey('diagnosis.question.${item.id}.alert'),
                      color: scheme.error,
                      semanticLabel: l10n.diagnosisAlertQuestion,
                    ),
                  ),
                Expanded(
                  child: Text(item.question, style: theme.textTheme.titleSmall),
                ),
                if (missing)
                  Text(
                    l10n.diagnosisNotAnswered,
                    style: TextStyle(color: scheme.error),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (isYesNo(item))
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: answerYes,
                    label: Text(l10n.diagnosisYes),
                  ),
                  ButtonSegment(value: answerNo, label: Text(l10n.diagnosisNo)),
                ],
                selected: {?answer?.answer},
                emptySelectionAllowed: answer == null,
                onSelectionChanged: (s) =>
                    viewModel.setAnswer(item.id, s.single),
              )
            else
              FormTextField(
                key: ValueKey('diagnosis.question.${item.id}.text'),
                label: l10n.diagnosisAnswerLabel,
                text: answer?.answer ?? '',
                onChanged: (text) => viewModel.setAnswer(item.id, text),
                maxLength: noteMaxLength,
              ),
            if (item.answerType == AnswerType.yesNoDetails &&
                answer?.answer == answerYes) ...[
              const SizedBox(height: AppSpacing.md),
              FormTextField(
                key: ValueKey('diagnosis.question.${item.id}.details'),
                label: l10n.diagnosisDetailsLabel,
                text: answer?.details ?? '',
                onChanged: (text) => viewModel.setAnswerDetails(item.id, text),
                maxLength: noteMaxLength,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
