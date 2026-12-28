import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';
import 'book_pages_border.dart';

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
      primaryContainer: AppColors.tint,
      onPrimaryContainer: AppColors.secondary,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      secondaryContainer: AppColors.tint,
      onSecondaryContainer: AppColors.secondary,
      error: AppColors.error,
      onError: AppColors.onError,
      errorContainer: AppColors.errorTint,
      onErrorContainer: AppColors.crimson,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      onSurfaceVariant: AppColors.outline,
      surfaceContainerLowest: AppColors.surface,
      surfaceContainerLow: AppColors.surface,
      surfaceContainer: AppColors.surface,
      surfaceContainerHigh: AppColors.surface,
      surfaceContainerHighest: AppColors.neutralTint,
      surfaceTint: AppColors.surface,
      outline: AppColors.outline,
      outlineVariant: AppColors.divider,
    );
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radius));
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: AppColors.background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
    );
    final text = _textTheme(base.textTheme);
    final buttonText = text.labelLarge;

    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        // More room than the pages take, because the bar centres its title.
        toolbarHeight: kToolbarHeight + BookPagesBorder.depth + AppSpacing.sm,
        shape: const BookPagesBorder(),
        titleTextStyle: text.titleLarge?.copyWith(color: AppColors.onPrimary),
        systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.onPrimary,
        unselectedLabelColor: AppColors.onPrimary,
        indicatorColor: AppColors.onPrimary,
        dividerColor: Colors.transparent,
        labelStyle: buttonText,
        unselectedLabelStyle: buttonText?.copyWith(fontWeight: FontWeight.w400),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.tint,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.secondary
                : AppColors.outline,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelSmall?.copyWith(
            // Five Arabic labels fit side by side on a 360 pixel phone.
            fontSize: 11,
            color: selected ? AppColors.secondary : AppColors.outline,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          );
        }),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.divider),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minTouchSize,
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: minTouchSize,
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minTouchSize,
          shape: shape,
          textStyle: buttonText,
          foregroundColor: AppColors.secondary,
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.fieldBorder),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: minTouchSize,
          shape: shape,
          textStyle: buttonText,
          foregroundColor: AppColors.secondary,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: minTouchSize)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.radius)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: const BorderSide(color: AppColors.fieldBorder),
        ),
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: AppSpacing.minTouchTarget,
        titleTextStyle: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
        subtitleTextStyle: text.bodyMedium?.copyWith(color: AppColors.outline),
      ),
    );
  }

  /// The type scale. Arabic letters join, so no style spaces its letters.
  static TextTheme _textTheme(TextTheme base) {
    TextStyle? style(TextStyle? of, double size, FontWeight weight, [double height = 1.4]) =>
        of?.copyWith(fontSize: size, fontWeight: weight, height: height, letterSpacing: 0);
    const body = AppTypography.bodyHeight;
    return base.copyWith(
      headlineSmall: style(base.headlineSmall, AppTypography.nameSize, FontWeight.w600),
      titleLarge: style(base.titleLarge, AppTypography.titleSize, FontWeight.w600),
      titleMedium: style(base.titleMedium, AppTypography.sectionSize, FontWeight.w600),
      titleSmall: style(base.titleSmall, AppTypography.detailSize, FontWeight.w600),
      bodyLarge: style(base.bodyLarge, AppTypography.bodySize, FontWeight.w400, body),
      bodyMedium: style(base.bodyMedium, AppTypography.detailSize, FontWeight.w400, body),
      bodySmall: style(base.bodySmall, 13, FontWeight.w400, body),
      labelLarge: style(base.labelLarge, AppTypography.bodySize, FontWeight.w600),
      labelMedium: style(base.labelMedium, 13, FontWeight.w500),
      labelSmall: style(base.labelSmall, 12, FontWeight.w400),
    );
  }
}
