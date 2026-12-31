import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// The heading of a part of a screen, with an optional [subtitle] under it and, at the
/// other end, a [count], a short [note] or an [action].
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.count,
    this.danger = false,
    this.note,
    this.action,
  });

  final String title;
  final String? subtitle;

  /// How many items the part holds.
  final int? count;

  /// The items need the user: the count is crimson.
  final bool danger;
  final String? note;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.outline);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.lg - AppSpacing.xs, bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: Text(title, style: text.titleMedium)),
                if (subtitle case final subtitle?) Text(subtitle, style: muted),
              ],
            ),
          ),
          if (count case final count?)
            Container(
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              alignment: AlignmentDirectional.center,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.sm),
              decoration: ShapeDecoration(
                color: danger ? AppColors.errorTint : AppColors.tint,
                shape: const StadiumBorder(),
              ),
              child: Text(
                '$count',
                style: text.labelMedium?.copyWith(
                  color: danger ? AppColors.crimson : AppColors.secondary,
                ),
              ),
            ),
          if (note case final note?) Flexible(child: Text(note, style: muted)),
          ?action,
        ],
      ),
    );
  }
}
