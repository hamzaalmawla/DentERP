import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/theme/book_pages_border.dart';

/// A header that says whose screen this is: a [title], such as the patient's name, over a
/// line of [subtitle].
class AppBarTitle extends StatelessWidget {
  const AppBarTitle({
    super.key,
    required this.title,
    required this.subtitle,
    this.titleLines = 1,
  });

  final String title;
  final String subtitle;

  /// How many lines [title] may take; see [linesFor].
  final int titleLines;

  /// The app bar does not grow its title further than this.
  static const double _maxTextScale = 1.34;

  /// Two when [title] does not fit on one line beside a back button, else one.
  static int linesFor(BuildContext context, String title) {
    final painter = TextPainter(
      text: TextSpan(
        text: title,
        style: Theme.of(context).appBarTheme.titleTextStyle,
      ),
      textDirection: Directionality.of(context),
      textScaler: _scaler(context),
      maxLines: 1,
    )..layout();
    final room =
        MediaQuery.sizeOf(context).width -
        kToolbarHeight -
        2 * NavigationToolbar.kMiddleSpacing;
    final lines = painter.width > room ? 2 : 1;
    painter.dispose();
    return lines;
  }

  /// The height of an app bar whose title takes [lines].
  static double toolbarHeightFor(BuildContext context, int lines) {
    final style = Theme.of(context).appBarTheme.titleTextStyle;
    final line =
        _scaler(context).scale(style?.fontSize ?? AppTypography.titleSize) *
        (style?.height ?? AppTypography.bodyHeight);
    return kToolbarHeight +
        BookPagesBorder.depth +
        AppSpacing.sm +
        (lines - 1) * line;
  }

  static TextScaler _scaler(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: _maxTextScale);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      // Over the pages at the bottom of the bar.
      padding: const EdgeInsetsDirectional.only(
        bottom: AppSpacing.sm + AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, maxLines: titleLines, overflow: TextOverflow.ellipsis),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodyMedium?.copyWith(
              color: AppColors.onPrimary,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
