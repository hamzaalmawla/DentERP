/// How a tooth is drawn for its codes. The letters are those of the paper form F1;
/// a letter that is not one of them changes nothing on the model, and the chart
/// still shows its badge.
class ToothLook {
  const ToothLook(this.letters);

  factory ToothLook.of(Iterable<String> letters) =>
      ToothLook({for (final letter in letters) letter.trim().toUpperCase()});

  final Set<String> letters;

  bool get decayed => letters.contains('D');
  bool get filled => letters.contains('F');
  bool get necrotic => letters.contains('N');
  bool get crowned => letters.contains('C');
  bool get rootOnly => letters.contains('R');
  bool get rootTreated => letters.contains('E');
  bool get implant => letters.contains('I') && !missing;
  bool get missing => letters.contains('M');
  bool get impacted => letters.contains('U');
  bool get primary => letters.contains('P');
}
