import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../models/diagnoses.dart';
import '../models/enums.dart';
import '../models/lookups.dart';
import 'periodontal_index.dart';

/// Index entry (design section 10, "Key widgets"): each configured tooth and
/// surface with a segmented control of its score range (0–3 by default), and
/// each index computed live below its sites.
///
/// The widget shows [scores] and reports each change through [onChanged]; with
/// no [onChanged] it is read-only, one line for each site (supervisor review).
class PeriodontalIndices extends StatelessWidget {
  const PeriodontalIndices({
    super.key,
    required this.definitions,
    required this.scores,
    this.onChanged,
  });

  /// The index sites from the lookups, in their configured order.
  final List<IndexDefinition> definitions;
  final List<IndexScore> scores;
  final ValueChanged<List<IndexScore>>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final kind in indexKindsOf(definitions)) ...[
          Text(_kindName(l10n, kind), style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final definition in definitions.where((d) => d.kind == kind))
            _SiteRow(
              key: ValueKey('index-site-${definition.id}'),
              definition: definition,
              score: _scoreOf(definition),
              onChanged: onChanged == null
                  ? null
                  : (score) => onChanged!(setIndexScore(scores, definition, score)),
            ),
          _IndexValue(
            name: _kindName(l10n, kind),
            value: periodontalIndex(definitions, scores, kind),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ],
    );
  }

  int? _scoreOf(IndexDefinition definition) {
    for (final s in scores) {
      if (s.definitionId == definition.id && isScoreInRange(definition, s.score)) {
        return s.score;
      }
    }
    return null;
  }

  static String _kindName(AppLocalizations l10n, IndexKind kind) => switch (kind) {
    IndexKind.calculus => l10n.clinicalIndexCalculus,
    IndexKind.plaque => l10n.clinicalIndexPlaque,
    IndexKind.unknown => l10n.clinicalIndexOther,
  };
}

class _SiteRow extends StatelessWidget {
  const _SiteRow({super.key, required this.definition, required this.score, this.onChanged});

  final IndexDefinition definition;
  final int? score;
  final ValueChanged<int?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final surface = switch (definition.surface) {
      Surface.buccal => l10n.clinicalSurfaceBuccal,
      Surface.lingual => l10n.clinicalSurfaceLingual,
      Surface.unknown => l10n.clinicalSurfaceOther,
    };
    if (onChanged == null) {
      return Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Expanded(child: Text(l10n.clinicalIndexSite(definition.tooth, surface))),
            Text(score?.toString() ?? '–', style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.clinicalIndexSite(definition.tooth, surface)),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<int>(
              segments: [
                for (var s = definition.minScore; s <= definition.maxScore; s++)
                  ButtonSegment(value: s, label: Text('$s')),
              ],
              selected: {?score},
              emptySelectionAllowed: true,
              showSelectedIcon: false,
              onSelectionChanged: (s) => onChanged!(s.isEmpty ? null : s.first),
            ),
          ),
        ],
      ),
    );
  }
}

class _IndexValue extends StatelessWidget {
  const _IndexValue({required this.name, required this.value});

  final String name;
  final double? value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(AppSpacing.radius),
        ),
        child: Text(
          value == null
              ? l10n.clinicalIndexNotScored(name)
              : l10n.clinicalIndexValue(name, formatIndex(value!)),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(color: scheme.onPrimaryContainer),
        ),
      ),
    );
  }
}
