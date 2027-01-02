import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/clinical/clinical.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/diagnosis_form.dart';
import '../model/wizard_step.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';
import 'exam_widgets.dart';
import 'step_widgets.dart';

/// Part 4: the areas of the mouth, one on each page: normal, or a finding with a note. The 3D
/// mouth turns to each area, and a tap on it goes to another one. Then
/// all of them, with room for a general note.
class SoftTissueStep extends ConsumerStatefulWidget {
  const SoftTissueStep({
    super.key,
    required this.state,
    required this.viewModel,
    required this.onNext,
  });

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;
  final VoidCallback onNext;

  @override
  ConsumerState<SoftTissueStep> createState() => _SoftTissueStepState();
}

class _SoftTissueStepState extends ConsumerState<SoftTissueStep> with AnswerPause {
  /// The area on the page; null shows all of them.
  late int? _at = _firstOpen();

  DiagnosisForm get _form => widget.state.form;
  List<SoftTissueSite> get _sites => widget.state.lookups.softTissueSites;

  int? _firstOpen([int from = 0]) {
    final at = _sites.indexWhere((site) => _form.findingOf(site.id) == null, from);
    if (at >= 0) return at;
    return from == 0 ? null : _firstOpen();
  }

  void _move() => _at = _firstOpen((_at ?? 0) + 1);

  void _mark(SoftTissueSite site, {required bool isNormal}) {
    if (paused) return;
    widget.viewModel.setSite(site.id, isNormal: isNormal);
    // A finding stays, so it can be described.
    if (isNormal) thenMoveOn(_move).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final at = _at;
    return at == null ? _all(context) : _area(context, at);
  }

  /// Keeps one 3D mouth from area to area, so that it turns instead of starting again.
  final _mouthKey = GlobalKey();

  /// The 3D mouth turned to [site]; null where it cannot be drawn.
  Widget? _mouth(SoftTissueSite site) {
    final loading = ref.watch(mouthModelProvider);
    if (loading.isLoading) return const Center(child: CircularProgressIndicator());
    final draw = loading.value;
    if (draw == null) return null;
    final mouth = draw(
      area: site.area,
      findings: {
        for (final other in _sites)
          if (!(_form.findingOf(other.id)?.isNormal ?? true)) other.area,
      },
      onArea: (area) {
        final touched = _sites.indexWhere((other) => other.area == area);
        if (touched >= 0) setState(() => _at = touched);
      },
    );
    return KeyedSubtree(key: _mouthKey, child: mouth);
  }

  Widget _area(BuildContext context, int at) {
    final l10n = AppLocalizations.of(context);
    final site = _sites[at];
    final finding = _form.findingOf(site.id);
    final found = finding != null && !finding.isNormal;
    return AbsorbPointer(
      absorbing: paused,
      child: PartPage(
        key: ValueKey('diagnosis.site.${site.id}'),
        actions: [
          if (found)
            ButtonPair(
              first: FilledButton(
                key: const ValueKey('diagnosis.site.next'),
                onPressed: () => setState(_move),
                child: Text(l10n.diagnosisNext),
              ),
              second: OutlinedButton(
                key: const ValueKey('diagnosis.normal'),
                onPressed: () => _mark(site, isNormal: true),
                child: Text(l10n.diagnosisNormal),
              ),
            )
          else
            ButtonPair(
              first: AnswerButton(
                key: const ValueKey('diagnosis.normal'),
                label: l10n.diagnosisNormal,
                selected: finding != null,
                color: AppColors.onSuccessTint,
                onPressed: () => _mark(site, isNormal: true),
              ),
              second: AnswerButton(
                key: const ValueKey('diagnosis.finding'),
                label: l10n.diagnosisFinding,
                selected: false,
                onPressed: () => _mark(site, isNormal: false),
              ),
            ),
        ],
        child: OneQuestion(
          number: at + 1,
          total: _sites.length,
          title: site.name,
          model: _mouth(site),
          onPrevious: at == 0 ? null : () => setState(() => _at = at - 1),
          children: [
            if (found) ...[
              const SizedBox(height: AppSpacing.md),
              FormTextField(
                key: ValueKey('diagnosis.site.${site.id}.note'),
                hint: l10n.diagnosisSiteNoteLabel,
                text: finding.note,
                onChanged: (text) => widget.viewModel.setSiteNote(site.id, text),
                maxLength: noteMaxLength,
                minLines: 3,
                autofocus: finding.note.isEmpty,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _all(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    bool isNormal(SoftTissueSite site) => _form.findingOf(site.id)?.isNormal ?? true;
    final sites = _sites.indexed.toList();
    return PartPage(
      actions: [NextButton(state: widget.state, onNext: widget.onNext)],
      child: StepBody(
        children: [
          StepQuestion(l10n.diagnosisMouthTitle),
          StepHint(l10n.diagnosisMouthHint),
          for (final problem in widget.state.shownProblemsOf(WizardStep.softTissue))
            ProblemText(problem),
          GroupedCard(
            divided: true,
            children: [
              for (final (at, site) in [
                ...sites.where((entry) => !isNormal(entry.$2)),
                ...sites.where((entry) => isNormal(entry.$2)),
              ])
                ItemRow(
                  key: ValueKey('diagnosis.area.${site.id}'),
                  title: site.name,
                  lines: [
                    if (!isNormal(site) && _form.findingOf(site.id)!.note.trim().isNotEmpty)
                      Text(_form.findingOf(site.id)!.note.trim()),
                  ],
                  value: Text(
                    isNormal(site) ? l10n.diagnosisNormal : l10n.diagnosisFinding,
                    style: text.labelLarge?.copyWith(
                      color: isNormal(site) ? AppColors.outline : AppColors.error,
                    ),
                  ),
                  onTap: () => setState(() => _at = at),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          FormTextField(
            key: const ValueKey('diagnosis.softTissueNotes'),
            label: l10n.diagnosisSoftTissueNotesLabel,
            text: _form.softTissueNotes,
            onChanged: widget.viewModel.setSoftTissueNotes,
            maxLength: sectionTextMaxLength,
            minLines: 2,
            maxLines: 6,
          ),
        ],
      ),
    );
  }
}
