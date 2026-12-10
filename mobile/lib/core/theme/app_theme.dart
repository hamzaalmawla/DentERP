import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// The app's one theme, built from the tokens in `app_tokens.dart`.
/// A dark theme is out of scope for release 1.
abstract final class AppTheme {
  /// The minimum size of every button, as a [Size].
  static const Size minTouchSize = Size.square(AppSpacing.minTouchTarget);

  /// The light theme. Every button, chip and icon button is at least
  /// [AppSpacing.minTouchTarget] logical pixels in both directions.
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      error: AppColors.error,
      onError: AppColors.onError,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      outline: AppColors.outline,
    );
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radius));
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: AppTypography.fontFamily,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        bodyLarge: base.textTheme.bodyLarge?.copyWith(
          fontSize: AppTypography.bodySize,
          height: AppTypography.bodyHeight,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(height: AppTypography.bodyHeight),
        titleLarge: base.textTheme.titleLarge?.copyWith(fontSize: AppTypography.titleSize),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: minTouchSize, shape: shape),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(minimumSize: minTouchSize, shape: shape),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: minTouchSize, shape: shape),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: minTouchSize, shape: shape),
      ),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: minTouchSize)),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.radius)),
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      ),
      listTileTheme: const ListTileThemeData(minTileHeight: AppSpacing.minTouchTarget),
    );
  }
}
