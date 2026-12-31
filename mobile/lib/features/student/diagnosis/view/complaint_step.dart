import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../model/diagnosis_checks.dart';
import '../model/diagnosis_form.dart';
import '../model/wizard_step.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';
import 'exam_widgets.dart';
import 'step_widgets.dart';

/// Part 1: the chief complaint (required).
class ComplaintStep extends StatelessWidget {
  const ComplaintStep({
    super.key,
    required this.state,
    required this.viewModel,
    required this.onNext,
  });

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final missing = state
        .shownProblemsOf(WizardStep.complaint)
        .contains(DiagnosisProblem.complaintMissing);
    return PartPage(
      actions: [NextButton(state: state, onNext: onNext)],
      child: StepBody(
        children: [
          StepQuestion(l10n.diagnosisComplaintQuestion),
          const SizedBox(height: AppSpacing.sm),
          ProblemAnchor(
            active: missing,
            child: FormTextField(
              key: const ValueKey('diagnosis.complaint'),
              hint: l10n.diagnosisComplaintLabel,
              text: state.form.chiefComplaint,
              onChanged: viewModel.setComplaint,
              maxLength: sectionTextMaxLength,
              minLines: 4,
              maxLines: 10,
              errorText: missing ? l10n.diagnosisComplaintMissing : null,
            ),
          ),
        ],
      ),
    );
  }
}
