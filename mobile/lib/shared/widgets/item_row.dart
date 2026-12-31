import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// One item of a list, as a row of a [GroupedCard]: what it is, a few [lines] about it, and
/// an arrow when it opens something.
class ItemRow extends StatelessWidget {
  const ItemRow({
    super.key,
    this.leading,
    required this.title,
    this.semanticTitle,
    this.lines = const [],
    this.value,
    this.onTap,
  });

  /// The least height of a row.
  static const double rowHeight = 64;

  /// A [LeadTile], or a plain icon in a row of one line.
  final Widget? leading;
  final String title;

  /// What a screen reader says for [title], when it is not the same.
  final String? semanticTitle;

  /// The details under the title, each on its own line.
  final List<Widget> lines;

  /// What stands before the arrow, such as a count.
  final Widget? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsetsDirectional.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    horizontalTitleGap: AppSpacing.sm + AppSpacing.xs,
    minTileHeight: rowHeight,
    iconColor: AppColors.secondary,
    leading: leading,
    title: Text(
      title,
      semanticsLabel: semanticTitle,
      style: const TextStyle(fontWeight: FontWeight.w600),
    ),
    subtitle: lines.isEmpty
        ? null
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: lines),
    trailing: value == null && onTap == null
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ?value,
              if (onTap != null) ...[
                const SizedBox(width: AppSpacing.sm),
                // Mirrored in Arabic.
                const Icon(Icons.chevron_right, color: AppColors.outline),
              ],
            ],
          ),
    onTap: onTap,
  );
}
