import '../../../../l10n/app_localizations.dart';
import '../model/work_card_progress.dart';

/// How a card is named (ST-07: one card per course and term).
extension WorkCardTitle on WorkCardSummary {
  /// The course in the app's language and the term. An empty course name falls back to the
  /// other language, then to the card number.
  String title(AppLocalizations l10n) {
    final course = _courseName(l10n.localeName);
    final term = termName.trim();
    if (course.isEmpty) return l10n.workcardsCardTitle(cardNo);
    if (term.isEmpty) return course;
    return l10n.workcardsCourseTitle(_isolated(course), _isolated(_withYearInOrder(term)));
  }

  /// The card number under [title], or null when the title is the card number already.
  String? subtitle(AppLocalizations l10n) =>
      _courseName(l10n.localeName).isEmpty ? null : l10n.workcardsCardTitle(cardNo);

  String _courseName(String languageCode) {
    final (preferred, other) = languageCode == 'en'
        ? (courseNameEn, courseNameAr)
        : (courseNameAr, courseNameEn);
    return preferred.trim().isNotEmpty ? preferred.trim() : other.trim();
  }

  /// [term] with its academic year isolated again: in a name with Arabic words, such as
  /// "2026–2027 الفصل الأول", the whole name is right to left and turns the year around.
  static String _withYearInOrder(String term) =>
      term.replaceAllMapped(_yearRange, (match) => _isolated(match[0]!));

  static final RegExp _yearRange = RegExp(r'(?<!\d)\d{4}[-–]\d{4}(?!\d)');

  /// [text] with its own direction (Unicode FSI and PDI). Without it "2026-2027" next to
  /// Arabic text is drawn as "2027-2026".
  static String _isolated(String text) => '\u2068$text\u2069';
}
