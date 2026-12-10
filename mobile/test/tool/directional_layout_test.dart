import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/directional_check.dart';

void main() {
  test('lib/ uses only directional insets, alignments and radii', () {
    final violations = scanDirectory(Directory('lib'));
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('the scanner finds each non-directional value', () {
    const source = '''
padding: EdgeInsets.only(left: 8),
padding: EdgeInsets.fromLTRB(1, 2, 3, 4),
alignment: Alignment.centerLeft,
alignment: Alignment.topRight,
borderRadius: BorderRadius.only(topLeft: r),
textAlign: TextAlign.right,
''';
    expect(scanSource('x.dart', source).map((v) => v.line), [1, 2, 3, 4, 5, 6]);
  });

  test('the scanner allows directional values, comments and marked lines', () {
    const source = '''
padding: EdgeInsetsDirectional.only(start: 8),
padding: const EdgeInsets.symmetric(horizontal: 8),
alignment: AlignmentDirectional.centerStart,
alignment: Alignment.center,
// Alignment.centerLeft is not allowed
textAlign: TextAlign.left, // directional-ok: phone numbers stay left to right
''';
    expect(scanSource('x.dart', source), isEmpty);
  });
}
