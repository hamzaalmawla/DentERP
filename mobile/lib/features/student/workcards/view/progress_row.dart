import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../model/work_card_progress.dart';

/// The name of a case type, or "Case type N" when the lookups do not have it.
String caseTypeLabel(AppLocalizations l10n, int id, String? name) =>
    (name == null || name.trim().isEmpty) ? l10n.workcardsCaseTypeFallback(id) : name;

/// How far a whole card is: "3 of 6" in large letters over a thin bar. When the course
/// requires no cases it says so instead, without a bar.
class CardProgress extends StatelessWidget {
  const CardProgress({super.key, required this.summary});

  final WorkCardSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyLarge?.copyWith(color: AppColors.outline);
    if (summary.requiredCount <= 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.workcardsNoneRequired, style: muted),
          if (summary.completed > 0) Text(l10n.workcardsDone(summary.completed), style: muted),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Text(
                l10n.workcardsCount(summary.completed, summary.requiredCount),
                style: text.headlineMedium?.copyWith(
                  fontSize: AppTypography.questionSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(l10n.workcardsCountLabel, style: muted),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        LinearProgressIndicator(
          value: summary.fraction,
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
      ],
    );
  }
}

/// One case type of a card: a circle for each required case, filled when it is done.
class CaseTypeRow extends StatelessWidget {
  CaseTypeRow({required this.progress})
    : super(key: ValueKey('workcard.type.${progress.caseTypeId}'));

  final CaseTypeProgress progress;

  /// More circles than this are written as a number.
  static const int _maxCircles = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.outline);
    final required = progress.requiredCount;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  caseTypeLabel(l10n, progress.caseTypeId, progress.name),
                  style: text.bodyLarge,
                ),
                if (required <= 0) Text(l10n.workcardsNoneRequired, style: muted),
                // More than the course asks for still counts.
                if (progress.completed > required)
                  Text(l10n.workcardsDone(progress.completed), style: muted),
              ],
            ),
          ),
          if (required > _maxCircles)
            Text(l10n.workcardsCount(progress.completed, required), style: text.titleMedium)
          else if (required > 0)
            Semantics(
              container: true,
              label: l10n.workcardsDoneOfRequired(progress.completed, required),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xs,
                children: [
                  for (var i = 0; i < required; i++) _Circle(done: i < progress.completed),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.done});

  final bool done;

  static const double _size = 26;

  @override
  Widget build(BuildContext context) => Container(
    width: _size,
    height: _size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: done ? AppColors.successTint : null,
      border: done ? null : Border.all(color: AppColors.fieldBorder, width: 1.5),
    ),
    child: done ? const Icon(Icons.check, size: 18, color: AppColors.onSuccessTint) : null,
  );
}
