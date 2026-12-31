import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// The app's one theme, built from the tokens in `app_tokens.dart`.
/// A dark theme is out of scope for release 1.
abstract final class AppTheme {
  /// The minimum size of every button, as a [Size].
  static const Size minTouchSize = Size.square(AppSpacing.minTouchTarget);

  /// The minimum size of the main and quiet buttons.
  static const Size buttonSize = Size(AppSpacing.minTouchTarget, AppSpacing.buttonHeight);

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
      surfaceContainerHighest: AppColors.fill,
      tertiaryContainer: AppColors.warningTint,
      onTertiaryContainer: AppColors.onWarningTint,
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
      // A quiet header; a main page has its own blue one (`MainAppBar`).
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: kToolbarHeight + AppSpacing.xs,
        systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.secondary,
        unselectedLabelColor: AppColors.outline,
        indicatorColor: AppColors.primary,
        dividerColor: AppColors.divider,
        labelStyle: buttonText,
        unselectedLabelStyle: buttonText?.copyWith(fontWeight: FontWeight.w400),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.tint,
        indicatorShape: shape,
        height: 72,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? AppColors.secondary : AppColors.outline,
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
        color: AppColors.fill,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.cardRadius)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.divider),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: buttonSize, shape: shape, textStyle: buttonText),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: minTouchSize,
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      // The quiet button beside or above the main one.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: shape,
          textStyle: buttonText,
          foregroundColor: AppColors.secondary,
          backgroundColor: AppColors.fill,
          side: BorderSide.none,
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
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          // Flutter draws the segments 8 pixels lower than the area that takes the tap.
          minimumSize: const WidgetStatePropertyAll(Size(48, 56)),
          side: const WidgetStatePropertyAll(BorderSide(color: AppColors.surface, width: 2)),
          shape: WidgetStatePropertyAll(shape),
          textStyle: WidgetStatePropertyAll(text.labelLarge?.copyWith(fontWeight: FontWeight.w500)),
          backgroundColor: _whenSelected(AppColors.primary, AppColors.fill),
          foregroundColor: _whenSelected(AppColors.onPrimary, AppColors.onSurface),
          iconColor: _whenSelected(AppColors.onPrimary, AppColors.secondary),
        ),
      ),
      chipTheme: ChipThemeData(
        color: _whenSelected(AppColors.primary, AppColors.fill),
        side: BorderSide.none,
        shape: shape,
        checkmarkColor: AppColors.onPrimary,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm + 2,
        ),
        labelStyle: text.bodyLarge?.copyWith(
          height: 1.3,
          color: WidgetStateColor.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? AppColors.onPrimary : AppColors.onSurface,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsetsDirectional.all(AppSpacing.md),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.radius)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: const BorderSide(color: AppColors.fieldBorder, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.sheetRadius)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        titleTextStyle: text.titleLarge?.copyWith(color: AppColors.onSurface),
        contentTextStyle: text.bodyLarge?.copyWith(color: AppColors.onSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.sheetRadius)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.onSurface,
        contentTextStyle: text.bodyLarge?.copyWith(color: AppColors.surface),
        shape: shape,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.divider,
        linearMinHeight: 6,
        borderRadius: BorderRadius.circular(3),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: AppSpacing.minTouchTarget,
        titleTextStyle: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
        subtitleTextStyle: text.bodyMedium?.copyWith(color: AppColors.outline),
      ),
    );
  }

  static WidgetStateProperty<Color> _whenSelected(Color selected, Color other) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? selected : other,
      );

  /// The type scale. Arabic letters join, so no style spaces its letters.
  static TextTheme _textTheme(TextTheme base) {
    TextStyle? style(TextStyle? of, double size, FontWeight weight, [double height = 1.4]) =>
        of?.copyWith(fontSize: size, fontWeight: weight, height: height, letterSpacing: 0);
    const body = AppTypography.bodyHeight;
    return base.copyWith(
      headlineMedium: style(base.headlineMedium, AppTypography.questionSize, FontWeight.w600),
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
