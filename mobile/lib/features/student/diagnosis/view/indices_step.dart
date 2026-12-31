import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/clinical/clinical.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';
import 'exam_widgets.dart';
import 'step_widgets.dart';
import 'wizard_labels.dart';

/// Part 5: the calculus and plaque scores, one tooth on each page. Each surface offers only
/// its configured range (US-11). The part may stay empty.
class IndicesStep extends StatefulWidget {
  const IndicesStep({
    super.key,
    required this.state,
    required this.viewModel,
    required this.onNext,
  });

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;
  final VoidCallback onNext;

  @override
  State<IndicesStep> createState() => _IndicesStepState();
}

class _IndicesStepState extends State<IndicesStep> with AnswerPause {
  /// The tooth on the page; null shows the result.
  late int? _tooth = _firstOpen();

  List<IndexDefinition> get _definitions => widget.state.lookups.indexDefinitions;

  /// The teeth to score, in their configured order.
  List<int> get _teeth => {for (final d in _definitions) d.tooth}.toList();

  Iterable<IndexDefinition> _surfacesOf(int tooth) => _definitions.where((d) => d.tooth == tooth);

  int? _scoreOf(IndexDefinition definition) {
    for (final score in widget.state.form.indexScores) {
      if (score.definitionId == definition.id && isScoreInRange(definition, score.score)) {
        return score.score;
      }
    }
    return null;
  }

  bool _isFull(int tooth) => _surfacesOf(tooth).every((d) => _scoreOf(d) != null);

  int? _firstOpen() {
    final open = _teeth.where((tooth) => !_isFull(tooth));
    return open.isEmpty ? null : open.first;
  }

  void _score(IndexDefinition definition, int score) {
    if (paused) return;
    final wasFull = _isFull(definition.tooth);
    // A second tap on the same score takes it off.
    final chosen = _scoreOf(definition) == score ? null : score;
    widget.viewModel.setIndexScores(
      setIndexScore(widget.state.form.indexScores, definition, chosen),
    );
    final othersFull = _surfacesOf(definition.tooth)
        .every((d) => d.id == definition.id || _scoreOf(d) != null);
    if (chosen != null && !wasFull && othersFull) {
      thenMoveOn(() => _tooth = _firstOpen()).ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final tooth = _tooth;
    return AbsorbPointer(
      absorbing: paused,
      child: PartPage(
        actions: [
          NextButton(
            state: widget.state,
            onNext: widget.onNext,
            skip: tooth != null && widget.state.form.indexScores.isEmpty,
          ),
        ],
        child: StepBody(
          key: ValueKey('diagnosis.gum.$tooth'),
          children: [
            _TeethRow(
              teeth: _teeth,
              selected: tooth,
              isFull: _isFull,
              onTooth: (tooth) => setState(() => _tooth = tooth),
            ),
            const SizedBox(height: AppSpacing.md),
            if (tooth == null) ...[
              StepQuestion(l10n.diagnosisGumsTitle),
              StepHint(l10n.diagnosisGumsHint),
              for (final kind in indexKindsOf(_definitions))
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.sm),
                  child: Text(switch (periodontalIndex(
                    _definitions,
                    widget.state.form.indexScores,
                    kind,
                  )) {
                    final value? => l10n.clinicalIndexValue(
                      l10n.indexKindName(kind),
                      formatIndex(value),
                    ),
                    null => l10n.clinicalIndexNotScored(l10n.indexKindName(kind)),
                  }, style: text.titleLarge),
                ),
            ] else ...[
              StepQuestion(l10n.toothName(tooth)),
              for (final definition in _surfacesOf(tooth))
                _Scores(
                  key: ValueKey('index-site-${definition.id}'),
                  title: l10n.diagnosisGumsSurface(
                    l10n.indexKindName(definition.kind),
                    switch (definition.surface) {
                      Surface.buccal => l10n.clinicalSurfaceBuccal,
                      Surface.lingual => l10n.clinicalSurfaceLingual,
                      Surface.unknown => l10n.clinicalSurfaceOther,
                    },
                  ),
                  definition: definition,
                  score: _scoreOf(definition),
                  onScore: (score) => _score(definition, score),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The teeth to score, in one row: green when done, dark for the one on the page.
class _TeethRow extends StatelessWidget {
  const _TeethRow({
    required this.teeth,
    required this.selected,
    required this.isFull,
    required this.onTooth,
  });

  final List<int> teeth;
  final int? selected;
  final bool Function(int tooth) isFull;
  final ValueChanged<int> onTooth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Directionality(
      // Clinical layout, as in the chart: never mirrored.
      textDirection: TextDirection.ltr,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final tooth in teeth)
            Semantics(
              label: l10n.toothName(tooth),
              selected: tooth == selected,
              excludeSemantics: true,
              button: true,
              child: Material(
                color: tooth == selected
                    ? AppColors.onSurface
                    : isFull(tooth)
                    ? AppColors.successTint
                    : AppColors.fill,
                borderRadius: BorderRadius.circular(AppSpacing.radius),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: ValueKey('diagnosis.gum.tooth.$tooth'),
                  onTap: () => onTooth(tooth),
                  child: SizedBox(
                    width: 50,
                    height: AppSpacing.minTouchTarget,
                    child: Center(
                      child: Text(
                        '$tooth',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: tooth == selected
                              ? AppColors.surface
                              : isFull(tooth)
                              ? AppColors.onSuccessTint
                              : AppColors.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One surface: a button for each score of its range.
class _Scores extends StatelessWidget {
  const _Scores({
    super.key,
    required this.title,
    required this.definition,
    required this.score,
    required this.onScore,
  });

  final String title;
  final IndexDefinition definition;
  final int? score;
  final ValueChanged<int> onScore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // The paper form explains the scores 0 to 3 by how much of the tooth is covered.
    final words = [
      l10n.diagnosisScoreNone,
      l10n.diagnosisScoreThird,
      l10n.diagnosisScoreTwoThirds,
      l10n.diagnosisScoreMore,
    ];
    final explained = definition.minScore == 0 && definition.maxScore == 3;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var value = definition.minScore; value <= definition.maxScore; value++) ...[
                  if (value > definition.minScore) const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Semantics(
                      selected: value == score,
                      child: Material(
                        color: value == score ? AppColors.primary : AppColors.fill,
                        borderRadius: BorderRadius.circular(AppSpacing.radius),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => onScore(value),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: AppSpacing.buttonHeight),
                            padding: const EdgeInsetsDirectional.all(AppSpacing.xs),
                            alignment: AlignmentDirectional.center,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$value',
                                  style: text.titleLarge?.copyWith(
                                    color: value == score ? AppColors.onPrimary : null,
                                  ),
                                ),
                                if (explained)
                                  Text(
                                    words[value],
                                    textAlign: TextAlign.center,
                                    style: text.labelSmall?.copyWith(
                                      color: value == score
                                          ? AppColors.onPrimary
                                          : AppColors.outline,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
