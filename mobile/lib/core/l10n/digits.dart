import 'package:intl/intl.dart' show DateFormat;

import 'locale_controller.dart';

/// Writes dates and times with the digits 0 to 9 in every language of the app.
///
/// `DateFormat` writes them with ٠ to ٩ in Arabic, while the server's times, the file numbers,
/// the chair numbers and the grades use 0 to 9, so one screen showed both ١٤:١٥ and 14:00.
void useOneKindOfDigits() {
  for (final locale in appLocales) {
    DateFormat.useNativeDigitsByDefaultFor(locale.languageCode, false);
  }
}
