import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/lookups.dart';
import '../model/diagnosis_checks.dart';
import '../model/diagnosis_form.dart';
import '../model/wizard_step.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';
import 'step_widgets.dart';

/// Step 4: each soft tissue site is normal or has a finding with a note. The F1 oral
/// illustration is not shown: its image is not in the project yet. To be confirmed.
class SoftTissueStep extends StatelessWidget {
  const SoftTissueStep({
    super.key,
    required this.state,
    required this.viewModel,
  });

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final problems = state.shownProblemsOf(WizardStep.softTissue);
    final unexamined = problems.isEmpty
        ? const <int>{}
        : unexaminedSites(state.form, state.lookups);
    return StepBody(
      children: [
        StepHint(l10n.diagnosisSoftTissueHint),
        for (final problem in problems) ProblemText(problem),
        for (final site in state.lookups.softTissueSites)
          ProblemAnchor(
            active: unexamined.contains(site.id),
            child: _SiteRow(
              key: ValueKey('diagnosis.site.${site.id}'),
              site: site,
              finding: state.form.findingOf(site.id),
              missing: unexamined.contains(site.id),
              viewModel: viewModel,
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        FormTextField(
          key: const ValueKey('diagnosis.softTissueNotes'),
          label: l10n.diagnosisSoftTissueNotesLabel,
          text: state.form.softTissueNotes,
          onChanged: viewModel.setSoftTissueNotes,
          maxLength: sectionTextMaxLength,
          minLines: 2,
          maxLines: 6,
        ),
      ],
    );
  }
}

class _SiteRow extends StatelessWidget {
  const _SiteRow({
    super.key,
    required this.site,
    required this.finding,
    required this.missing,
    required this.viewModel,
  });

  final NamedItem site;
  final SoftTissueFinding? finding;
  final bool missing;
  final DiagnosisWizardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(site.name, style: theme.textTheme.titleSmall),
              ),
              if (missing)
                Text(
                  l10n.diagnosisNotExamined,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(l10n.diagnosisNormal)),
              ButtonSegment(value: false, label: Text(l10n.diagnosisFinding)),
            ],
            selected: {?finding?.isNormal},
            emptySelectionAllowed: finding == null,
            onSelectionChanged: (s) =>
                viewModel.setSite(site.id, isNormal: s.single),
          ),
          if (finding != null && !finding!.isNormal) ...[
            const SizedBox(height: AppSpacing.md),
            FormTextField(
              key: ValueKey('diagnosis.site.${site.id}.note'),
              label: l10n.diagnosisSiteNoteLabel,
              text: finding!.note,
              onChanged: (text) => viewModel.setSiteNote(site.id, text),
              maxLength: noteMaxLength,
            ),
          ],
        ],
      ),
    );
  }
}
