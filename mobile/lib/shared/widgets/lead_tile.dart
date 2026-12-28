import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// The square at the start of a work item: its tooth number, or an [icon] when it is not
/// about one tooth. Crimson when the item needs the user.
class LeadTile extends StatelessWidget {
  const LeadTile({
    super.key,
    this.number,
    this.semanticLabel,
    required this.icon,
    this.danger = false,
  });

  /// The tooth number (FDI).
  final int? number;

  /// What a screen reader says for [number], such as "Tooth 36".
  final String? semanticLabel;

  /// Shown when there is no [number].
  final IconData icon;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.error : AppColors.secondary;
    return Container(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      padding: const EdgeInsetsDirectional.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: danger ? AppColors.errorTint : AppColors.tint,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: number == null
            ? Icon(icon, color: color)
            : Text(
                '$number',
                semanticsLabel: semanticLabel,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color),
              ),
      ),
    );
  }
}
