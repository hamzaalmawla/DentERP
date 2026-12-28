import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../model/work_card_progress.dart';

/// The name of a case type, or "Case type N" when the lookups do not have it.
String caseTypeLabel(AppLocalizations l10n, int id, String? name) =>
    (name == null || name.trim().isEmpty) ? l10n.workcardsCaseTypeFallback(id) : name;

/// One line of done / required with its progress bar: a whole card or one case type. When the
/// course requires no cases it says so instead, without the bar and the tick of a finished one.
class ProgressRow extends StatelessWidget {
  const ProgressRow({
    super.key,
    required this.label,
    this.subtitle,
    required this.completed,
    required this.requiredCount,
    required this.fraction,
    this.emphasized = false,
  });

  /// One case type of a card.
  factory ProgressRow.caseType(CaseTypeProgress progress, AppLocalizations l10n, {Key? key}) =>
      ProgressRow(
        key: key,
        label: caseTypeLabel(l10n, progress.caseTypeId, progress.name),
        completed: progress.completed,
        requiredCount: progress.requiredCount,
        fraction: progress.fraction,
      );

  final String label;

  /// A second line under [label].
  final String? subtitle;
  final int completed;
  final int requiredCount;
  final double fraction;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hasRequirement = requiredCount > 0;
    final done = hasRequirement && completed >= requiredCount;
    final textStyle = emphasized ? theme.textTheme.titleSmall : theme.textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (done)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                  child: Icon(Icons.check_circle, size: 18, color: theme.colorScheme.primary),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: textStyle),
                    if (subtitle case final text?) Text(text, style: theme.textTheme.bodySmall),
                    if (!hasRequirement)
                      Text(l10n.workcardsNoneRequired, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              if (hasRequirement)
                Text(l10n.workcardsDoneOfRequired(completed, requiredCount), style: textStyle)
              else if (completed > 0)
                Text(l10n.workcardsDone(completed), style: textStyle),
            ],
          ),
          if (hasRequirement) ...[
            const SizedBox(height: AppSpacing.xs),
            LinearProgressIndicator(value: fraction),
          ],
        ],
      ),
    );
  }
}
