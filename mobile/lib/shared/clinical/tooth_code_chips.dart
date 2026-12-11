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
    final onColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return Container(
      constraints: BoxConstraints(minWidth: size, minHeight: size),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.xs),
      ),
      alignment: AlignmentDirectional.center,
      child: Text(
        code.letter,
        style: TextStyle(
          color: onColor,
          fontSize: size * 0.65,
          fontWeight: FontWeight.bold,
          height: 1,
        ),
      ),
    );
  }
}

/// The tooth codes from the lookup as chips; several can be chosen. With no
/// [onToggle] the chips only show which codes are chosen.
class ToothCodeChips extends StatelessWidget {
  const ToothCodeChips({
    super.key,
    required this.codes,
    required this.selected,
    this.onToggle,
  });

  final List<ToothCode> codes;
  final Set<int> selected;
  final ValueChanged<int>? onToggle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final code in codes)
          FilterChip(
            key: ValueKey('tooth-code-${code.id}'),
            avatar: ToothCodeBadge(code: code),
            label: Text(code.meaning),
            selected: selected.contains(code.id),
            selectedColor: toothCodeColor(code.color).withValues(alpha: 0.25),
            onSelected: onToggle == null ? null : (_) => onToggle!(code.id),
          ),
      ],
    );
  }
}
