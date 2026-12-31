import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../models/lookups.dart';

/// Used when a tooth code's colour in the lookup cannot be read.
const Color toothCodeFallbackColor = Color(0xFF6B7280);

/// The colour of a tooth code from its lookup value (`#RRGGBB` or `#AARRGGBB`).
Color toothCodeColor(String hex) {
  final digits = hex.startsWith('#') ? hex.substring(1) : hex;
  final value = int.tryParse(digits, radix: 16);
  if (value == null) return toothCodeFallbackColor;
  return switch (digits.length) {
    6 => Color(0xFF000000 | value),
    8 => Color(value),
    _ => toothCodeFallbackColor,
  };
}

/// A tooth code's letter on its colour.
class ToothCodeBadge extends StatelessWidget {
  const ToothCodeBadge({super.key, required this.code, this.size = 18});

  final ToothCode code;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = toothCodeColor(code.color);
    final onColor = ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return Container(
      constraints: BoxConstraints(minWidth: size, minHeight: size),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 2),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppSpacing.xs)),
      // As narrow as its letter, also in a wide button.
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          code.letter,
          style: TextStyle(
            color: onColor,
            fontSize: size * 0.65,
            fontWeight: FontWeight.bold,
            height: 1,
          ),
        ),
      ),
    );
  }
}

/// The tooth codes from the lookup as large buttons, a letter over its meaning; several can
/// be chosen.
class ToothCodeGrid extends StatelessWidget {
  const ToothCodeGrid({
    super.key,
    required this.codes,
    required this.selected,
    required this.onToggle,
  });

  static const int columns = 5;

  final List<ToothCode> codes;
  final Set<int> selected;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var row = 0; row < codes.length; row += columns)
        Padding(
          padding: EdgeInsetsDirectional.only(top: row == 0 ? 0 : 6),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = row; i < row + columns; i++) ...[
                  if (i > row) const SizedBox(width: 6),
                  Expanded(
                    child: i < codes.length ? _button(context, codes[i]) : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ),
    ],
  );

  Widget _button(BuildContext context, ToothCode code) {
    final chosen = selected.contains(code.id);
    final color = toothCodeColor(code.color);
    return Semantics(
      selected: chosen,
      child: Material(
        color: chosen ? color.withValues(alpha: .14) : AppColors.fill,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: chosen ? color : Colors.transparent, width: 2),
          borderRadius: BorderRadius.circular(AppSpacing.radius),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('tooth-code-${code.id}'),
          onTap: () => onToggle(code.id),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 68),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 2, vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ToothCodeBadge(code: code, size: 24),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    code.meaning,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(height: 1.2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
