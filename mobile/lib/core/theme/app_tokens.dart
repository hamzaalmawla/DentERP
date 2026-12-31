import 'package:material_ui/material_ui.dart';

/// The design tokens of the app: colours, type and spacing, in one place
/// (design section 10, "Visual identity"). Screens read these through the
/// theme ([AppTheme.light]) and never hard-code a colour, size or font.
///
/// The colours come from the seal of the Faculty of Dentistry. Pages are white,
/// and a soft blue [fill] marks what can be tapped or belongs together, in place
/// of boxes and borders (docs/decisions.md, 2026-12-31). Crimson has one job:
/// something needs the user (returned work, a medical alert, a fault).
abstract final class AppColors {
  /// The blue ring of the seal: the header of a main page, main buttons, the selection.
  static const Color primary = Color(0xFF1A77B2);

  /// Text and icons on [primary].
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// A deeper blue: links, text on [tint], strong areas on the header.
  static const Color secondary = Color(0xFF125C8E);

  /// Text and icons on [secondary].
  static const Color onSecondary = Color(0xFFFFFFFF);

  /// A light blue behind selected items and informative labels.
  static const Color tint = Color(0xFFDCEBF6);

  /// A line on [secondary] or [primary].
  static const Color lineOnPrimary = Color(0xFF7FB6D9);

  /// The crimson of the seal: text on [errorTint].
  static const Color crimson = Color(0xFF6C1518);

  /// Errors, returned items and the patient alert banner: the crimson of the
  /// seal, brighter so it is seen at a glance.
  static const Color error = Color(0xFFA11D2B);

  /// Text and icons on [error].
  static const Color onError = Color(0xFFFFFFFF);

  /// Behind returned items and error notices.
  static const Color errorTint = Color(0xFFF9E4E5);

  /// The background of every screen.
  static const Color background = Color(0xFFFFFFFF);

  /// Behind cards, choices and quiet buttons on the white page.
  static const Color fill = Color(0xFFEDF3F8);

  /// Fields, sheets and the bottom bar.
  static const Color surface = Color(0xFFFFFFFF);

  /// Main text colour: the navy of the seal's letters.
  static const Color onSurface = Color(0xFF232947);

  /// Secondary text and hints.
  static const Color outline = Color(0xFF525C78);

  /// Dividers and quiet borders.
  static const Color divider = Color(0xFFD3DFE9);

  /// The border of text fields and outlined buttons.
  static const Color fieldBorder = Color(0xFF8FA6BC);

  /// Done, available: background and text.
  static const Color successTint = Color(0xFFDFF1E6);
  static const Color onSuccessTint = Color(0xFF1B6B45);

  /// Reserved, waiting: background and text.
  static const Color warningTint = Color(0xFFFBEDCB);
  static const Color onWarningTint = Color(0xFF7F5200);

  /// Closed, no state: background and text.
  static const Color neutralTint = Color(0xFFE4E8EF);
  static const Color onNeutralTint = Color(0xFF565C72);
}

/// Type tokens.
abstract final class AppTypography {
  /// Readex Pro, bundled in `assets/fonts`: made for easy reading, with Arabic
  /// and Latin drawn together.
  static const String fontFamily = 'Readex Pro';

  /// Body text size, large enough for Arabic script.
  static const double bodySize = 16;

  /// The details under a title: patient, file number, tooth.
  static const double detailSize = 14;

  /// Line height for body text; Arabic needs more than Latin.
  static const double bodyHeight = 1.5;

  /// The title of a section in a screen.
  static const double sectionSize = 17;

  /// Screen titles.
  static const double titleSize = 19;

  /// The user's name and the faculty's name.
  static const double nameSize = 22;

  /// The one thing a page asks, such as a question of the medical history.
  static const double questionSize = 27;
}

/// Spacing and size tokens, in logical pixels.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Corner radius of buttons and fields.
  static const double radius = 16;

  /// Corner radius of small things: status labels, badges.
  static const double smallRadius = 10;

  /// Corner radius of sheets and dialogs.
  static const double sheetRadius = 24;

  /// Corner radius of cards.
  static const double cardRadius = 16;

  /// The smallest size of anything the user taps (NFR-09: gloves, one hand).
  static const double minTouchTarget = 48;

  /// The height of the main buttons.
  static const double buttonHeight = 56;
}
