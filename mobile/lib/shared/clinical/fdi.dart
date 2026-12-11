import '../models/diagnoses.dart';

/// Which set of teeth the dental chart shows.
enum Dentition { permanent, primary }

/// FDI tooth numbering (ISO 3950): two digits, quadrant then position.
/// Permanent quadrants are 1–4 (positions 1–8); primary quadrants are 5–8
/// (positions 1–5).
abstract final class Fdi {
  /// The quadrants of [dentition] in chart order, each from the outermost tooth
  /// to the one at the midline on the viewer's left half and the reverse on the
  /// right half: upper right, upper left, lower right, lower left
  /// (18→11, 21→28, 48→41, 31→38 for permanent teeth).
  static List<List<int>> quadrants(Dentition dentition) {
    final (first, teeth) = switch (dentition) {
      Dentition.permanent => (1, 8),
      Dentition.primary => (5, 5),
    };
    List<int> outward(int q) => [for (var p = 1; p <= teeth; p++) q * 10 + p];
    List<int> inward(int q) => outward(q).reversed.toList();
    return [
      inward(first),
      outward(first + 1),
      inward(first + 3),
      outward(first + 2),
    ];
  }

  /// The dentition [tooth] belongs to, or `null` when it is not an FDI tooth.
  static Dentition? dentitionOf(int tooth) {
    final quadrant = tooth ~/ 10;
    final position = tooth % 10;
    if (quadrant >= 1 && quadrant <= 4 && position >= 1 && position <= 8) {
      return Dentition.permanent;
    }
    if (quadrant >= 5 && quadrant <= 8 && position >= 1 && position <= 5) {
      return Dentition.primary;
    }
    return null;
  }

  /// Whether [tooth] is a permanent or primary FDI tooth number.
  static bool isValid(int tooth) => dentitionOf(tooth) != null;
}

/// The code ids recorded for [tooth] in [findings].
Set<int> codesOfTooth(Iterable<ToothFinding> findings, int tooth) => {
  for (final f in findings)
    if (f.tooth == tooth) f.codeId,
};

/// [findings] with [codeId] added to [tooth], or removed when it is already
/// there. A tooth may carry several codes; each (tooth, code) pair is kept once.
List<ToothFinding> toggleToothCode(
  List<ToothFinding> findings,
  int tooth,
  int codeId,
) {
  if (!Fdi.isValid(tooth)) {
    throw ArgumentError.value(tooth, 'tooth', 'not an FDI tooth number');
  }
  final finding = ToothFinding(tooth: tooth, codeId: codeId);
  return findings.contains(finding)
      ? [
          for (final f in findings)
            if (f != finding) f,
        ]
      : [...findings, finding];
}
