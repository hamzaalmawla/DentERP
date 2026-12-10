/// Finds non-directional layout values in Dart sources. CLAUDE.md requires
/// `EdgeInsetsDirectional` and `AlignmentDirectional` so right-to-left layout
/// works; `test/tool/directional_layout_test.dart` runs this over `lib/`.
library;

import 'dart:io';

/// Each forbidden pattern with the directional value to use instead.
final Map<RegExp, String> forbiddenLayoutPatterns = <RegExp, String>{
  RegExp(r'\bEdgeInsets\.only\('): 'EdgeInsetsDirectional.only(start:/end:)',
  RegExp(r'\bEdgeInsets\.fromLTRB\('): 'EdgeInsetsDirectional.fromSTEB',
  RegExp(r'\bAlignment\.(top|center|bottom)(Left|Right)\b'): 'AlignmentDirectional.*Start/*End',
  RegExp(r'\bBorderRadius\.only\('): 'BorderRadiusDirectional.only',
  RegExp(r'\bTextAlign\.(left|right)\b'): 'TextAlign.start/end',
};

/// A forbidden value found at [path]:[line].
class DirectionalViolation {
  const DirectionalViolation(this.path, this.line, this.match, this.useInstead);

  final String path;
  final int line;
  final String match;
  final String useInstead;

  @override
  String toString() => '$path:$line: "$match" - use $useInstead';
}

/// Scans one source text. Lines with `// directional-ok` are skipped (for the
/// rare case that must not mirror, such as a phone number field).
List<DirectionalViolation> scanSource(String path, String source) {
  final violations = <DirectionalViolation>[];
  final lines = source.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (line.contains('// directional-ok')) continue;
    final code = line.split('//').first;
    forbiddenLayoutPatterns.forEach((pattern, useInstead) {
      for (final m in pattern.allMatches(code)) {
        violations.add(DirectionalViolation(path, i + 1, m.group(0)!, useInstead));
      }
    });
  }
  return violations;
}

/// Scans every hand-written `.dart` file under [dir] (generated files skipped).
List<DirectionalViolation> scanDirectory(Directory dir) {
  final files = dir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => !f.path.endsWith('.g.dart') && !f.path.endsWith('.freezed.dart'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  return [for (final f in files) ...scanSource(f.path, f.readAsStringSync())];
}
