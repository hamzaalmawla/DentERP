import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import 'item_row.dart';

/// Where one row of a checklist stands.
enum CheckState {
  /// Still to come: its number, quiet.
  todo,

  /// The one to do now: its number in blue on a tinted row.
  next,
  waiting,
  done,
  returned,

  /// Something in it is missing.
  problem,
}

/// One row of a checklist, such as a part of the diagnosis or a step of a case: a round
/// mark for its [state], its name and a few [lines] about it.
class CheckRow extends StatelessWidget {
  const CheckRow({
    super.key,
    required this.number,
    required this.state,
    required this.title,
    this.semanticTitle,
    this.lines = const [],
    this.onTap,
  });

  final int number;
  final CheckState state;
  final String title;

  /// What a screen reader says for [title].
  final String? semanticTitle;
  final List<Widget> lines;
  final VoidCallback? onTap;

  static const double _circle = 32;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, icon) = switch (state) {
      CheckState.todo => (AppColors.fill, AppColors.outline, null),
      CheckState.next => (AppColors.primary, AppColors.onPrimary, null),
      CheckState.waiting => (AppColors.tint, AppColors.secondary, Icons.hourglass_empty),
      CheckState.done => (AppColors.successTint, AppColors.onSuccessTint, Icons.check),
      CheckState.returned => (AppColors.errorTint, AppColors.error, Icons.undo),
      CheckState.problem => (AppColors.errorTint, AppColors.error, Icons.priority_high),
    };
    return Material(
      color: state == CheckState.next ? AppColors.fill : Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radius),
      clipBehavior: Clip.antiAlias,
      child: ItemRow(
        leading: Container(
          constraints: const BoxConstraints(minWidth: _circle, minHeight: _circle),
          decoration: ShapeDecoration(color: background, shape: const CircleBorder()),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: icon == null
                ? ExcludeSemantics(
                    child: Text(
                      '$number',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(color: foreground),
                    ),
                  )
                : Icon(icon, size: 20, color: foreground),
          ),
        ),
        title: title,
        semanticTitle: semanticTitle,
        lines: lines,
        onTap: onTap,
      ),
    );
  }
}
