import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import 'status_chip.dart';

/// One thing to know about the page, in a tinted box: that something waits, or is done.
class InfoBox extends StatelessWidget {
  const InfoBox({
    super.key,
    required this.text,
    this.icon = Icons.hourglass_empty,
    this.tone = StatusTone.info,
  });

  final String text;
  final IconData icon;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (background, foreground) = StatusChip.colorsFor(tone, theme.colorScheme);
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.sm + AppSpacing.xs),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Row(
        spacing: AppSpacing.sm + AppSpacing.xs,
        children: [
          Icon(icon, color: foreground),
          Expanded(
            child: Text(text, style: theme.textTheme.bodyLarge?.copyWith(color: foreground)),
          ),
        ],
      ),
    );
  }
}
