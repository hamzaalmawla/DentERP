import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import 'fdi.dart';

/// The words for a tooth's FDI number, for people who do not know the numbers by heart.
extension ToothNames on AppLocalizations {
  /// For example "Lower right first molar" for 46.
  String toothName(int tooth) {
    final position = tooth % 10;
    final primary = Fdi.dentitionOf(tooth) == Dentition.primary;
    // Quadrants run upper right, upper left, lower left, lower right, twice.
    final place = switch ((tooth ~/ 10 - 1) % 4) {
      0 => 'upperRight',
      1 => 'upperLeft',
      2 => 'lowerLeft',
      _ => 'lowerRight',
    };
    // In Arabic the place agrees with the gender of the tooth's name.
    final masculine = position == 3 || (!primary && (position == 4 || position == 5));
    return clinicalToothName(
      '${primary ? 'primary' : 'permanent'}$position',
      masculine ? '${place}M' : place,
    );
  }
}

/// A tooth by its number and its name, over what is asked about it.
class ToothTitle extends StatelessWidget {
  const ToothTitle({super.key, required this.tooth});

  final int tooth;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      header: true,
      liveRegion: true,
      child: Row(
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            alignment: AlignmentDirectional.center,
            decoration: BoxDecoration(
              color: AppColors.onSurface,
              borderRadius: BorderRadius.circular(AppSpacing.smallRadius),
            ),
            child: Text('$tooth', style: text.titleMedium?.copyWith(color: AppColors.surface)),
          ),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          Expanded(
            child: Text(AppLocalizations.of(context).toothName(tooth), style: text.titleMedium),
          ),
        ],
      ),
    );
  }
}
