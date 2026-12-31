import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// The colour family of a [StatusChip]. Screens map their own statuses to a tone; the
/// chip knows no status names.
enum StatusTone { neutral, info, success, warning, danger }

/// A small coloured label for a status (step, referral, ticket, chair). The [label] is
/// already localized by the caller.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.onTint = false,
  });

  final String label;
  final StatusTone tone;

  /// The chip lies on a row already coloured in its tone: it is white to stand out.
  final bool onTint;

  /// Background and foreground colours of [tone] in [scheme].
  static (Color, Color) colorsFor(
    StatusTone tone,
    ColorScheme scheme,
  ) => switch (tone) {
    StatusTone.neutral => (AppColors.neutralTint, AppColors.onNeutralTint),
    StatusTone.info => (scheme.primaryContainer, scheme.onPrimaryContainer),
    StatusTone.success => (AppColors.successTint, AppColors.onSuccessTint),
    StatusTone.warning => (AppColors.warningTint, AppColors.onWarningTint),
    StatusTone.danger => (scheme.errorContainer, scheme.onErrorContainer),
  };

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = colorsFor(
      tone,
      Theme.of(context).colorScheme,
    );
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.sm + AppSpacing.xs,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: onTint ? AppColors.surface : background,
        borderRadius: BorderRadius.circular(AppSpacing.smallRadius),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: foreground),
      ),
    );
  }
}
