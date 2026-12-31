import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/diagnoses.dart';
import '../model/diagnosis_checks.dart';
import '../model/diagnosis_form.dart';
import '../model/wizard_step.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';
import 'exam_widgets.dart';
import 'plan_item_sheet.dart';
import 'step_widgets.dart';
import 'wizard_labels.dart';

/// Part 7: the diagnosis (required) and the treatment plan (at least one item).
class DiagnosisStep extends StatelessWidget {
  const DiagnosisStep({
    super.key,
    required this.state,
    required this.viewModel,
    required this.onNext,
  });

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;
  final VoidCallback onNext;

  Future<void> _edit(BuildContext context, {int? index}) async {
    final item = await showPlanItemSheet(
      context,
      types: state.lookups.treatmentTypes,
      markedTeeth: {for (final f in state.form.toothFindings) f.tooth}.toList()..sort(),
      item: index == null ? null : state.form.planItems[index],
    );
    if (item == null) return;
    if (index == null) {
      viewModel.addPlanItem(item);
    } else {
      viewModel.replacePlanItem(index, item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final problems = state.shownProblemsOf(WizardStep.diagnosis);
    final names = {for (final t in state.lookups.treatmentTypes) t.id: t.name};
    return PartPage(
      actions: [NextButton(state: state, onNext: onNext)],
      child: StepBody(
        children: [
          StepQuestion(l10n.diagnosisTextQuestion),
          const SizedBox(height: AppSpacing.sm),
          ProblemAnchor(
            active: problems.contains(DiagnosisProblem.diagnosisMissing),
            child: FormTextField(
              key: const ValueKey('diagnosis.text'),
              hint: l10n.diagnosisTextLabel,
              text: state.form.diagnosisText,
              onChanged: viewModel.setDiagnosisText,
              maxLength: sectionTextMaxLength,
              minLines: 3,
              maxLines: 8,
              errorText: problems.contains(DiagnosisProblem.diagnosisMissing)
                  ? l10n.diagnosisTextMissing
                  : null,
            ),
          ),
          StepHeading(l10n.diagnosisPlanHeading),
          if (problems.contains(DiagnosisProblem.planMissing))
            ProblemAnchor(active: true, child: ProblemText(DiagnosisProblem.planMissing)),
          for (final (i, item) in state.form.planItems.indexed)
            _PlanTile(
              key: ValueKey('diagnosis.plan.$i'),
              item: item,
              name: names[item.treatmentTypeId] ?? l10n.diagnosisPlanUnknown(item.treatmentTypeId),
              onEdit: () => _edit(context, index: i),
              onRemove: () => viewModel.removePlanItem(i),
            ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            key: const ValueKey('diagnosis.plan.add'),
            onPressed: () => _edit(context),
            icon: const Icon(Icons.add),
            label: Text(l10n.diagnosisPlanAdd),
          ),
        ],
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    super.key,
    required this.item,
    required this.name,
    required this.onEdit,
    required this.onRemove,
  });

  final PlanEntryRequest item;
  final String name;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final teeth = item.teeth ?? const <int>[];
    final lines = [
      if (teeth.isNotEmpty) l10n.teethList(teeth),
      if (item.note.isNotEmpty) item.note,
    ];
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: ListTile(
        tileColor: AppColors.fill,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radius)),
        onTap: onEdit,
        title: Text(name),
        subtitle: lines.isEmpty ? null : Text(lines.join('\n')),
        trailing: IconButton(
          tooltip: l10n.diagnosisPlanRemove,
          icon: const Icon(Icons.delete_outline),
          onPressed: onRemove,
        ),
      ),
    );
  }
}
