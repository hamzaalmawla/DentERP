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
  });

  final String label;
  final StatusTone tone;

  /// Background and foreground colours of [tone] in [scheme].
  static (Color, Color) colorsFor(
    StatusTone tone,
    ColorScheme scheme,
  ) => switch (tone) {
    StatusTone.neutral => (scheme.surfaceContainerHighest, scheme.onSurface),
    StatusTone.info => (scheme.primaryContainer, scheme.onPrimaryContainer),
    StatusTone.success => (const Color(0xFFDCF2E3), const Color(0xFF1B5E20)),
    StatusTone.warning => (const Color(0xFFFFF0CC), const Color(0xFF7A4F00)),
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
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: foreground),
      ),
    );
  }
}
