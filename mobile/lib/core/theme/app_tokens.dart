import 'package:material_ui/material_ui.dart';

/// The design tokens of the app: colours, type and spacing, in one place
/// (design section 10, "Visual identity"). Screens read these through the
/// theme ([AppTheme.light]) and never hard-code a colour, size or font.
///
/// The SPU colours are placeholders. To be confirmed (SPU identity files):
/// the same colours go into the Unfold dashboard theme, so the app and the
/// dashboard look like one product.
abstract final class AppColors {
  /// Main brand colour. To be confirmed (SPU identity files).
  static const Color primary = Color(0xFF0B4F8A);

  /// Text and icons on [primary].
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Second brand colour. To be confirmed (SPU identity files).
  static const Color secondary = Color(0xFF1E9AA6);

  /// Text and icons on [secondary].
  static const Color onSecondary = Color(0xFFFFFFFF);

  /// Errors, returned items and the patient alert banner.
  static const Color error = Color(0xFFC62828);

  /// Text and icons on [error].
  static const Color onError = Color(0xFFFFFFFF);

  /// Page background and cards.
  static const Color surface = Color(0xFFFFFFFF);

  /// Main text colour on [surface].
  static const Color onSurface = Color(0xFF1C1F23);

  /// Secondary text, hints and dividers.
  static const Color outline = Color(0xFF6B7280);
}

/// Type tokens.
abstract final class AppTypography {
  /// The app font. `null` keeps the platform's default font, which draws
  /// Arabic with the device's own Arabic system font (Noto Naskh Arabic on
  /// Android, SF Arabic on iOS); no font file is bundled yet.
  /// To be confirmed (SPU identity files).
  static const String? fontFamily = null;

  /// Body text size, large enough for Arabic script.
  static const double bodySize = 16;

  /// Line height for body text; Arabic needs more than Latin.
  static const double bodyHeight = 1.5;

  /// Screen titles.
  static const double titleSize = 20;
}

/// Spacing and size tokens, in logical pixels.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Corner radius of buttons, fields and cards.
  static const double radius = 12;

  /// The smallest size of anything the user taps (NFR-09: gloves, one hand).
  static const double minTouchTarget = 48;
}
