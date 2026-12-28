/// A patient's file number as the server writes it (`2026-000013`), not part of a longer number.
final RegExp _fileNumber = RegExp(r'(?<!\d)\d{4}-\d{6,}(?!\d)');

/// [text] with every file number in it given its own direction (Unicode FSI and PDI), for a text
/// the server wrote. Without it `2026-000013` in an Arabic sentence is drawn as `000013-2026`.
///
/// Only for showing: the number the app sends or stores stays plain. The app's own texts have the
/// same two characters around `{fileNo}` in their ARB files.
String isolateFileNumbers(String text) =>
    text.replaceAllMapped(_fileNumber, (match) => '\u2068${match[0]}\u2069');
