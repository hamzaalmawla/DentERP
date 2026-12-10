import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Acceptance criterion of P2.1b: only lib/core/api/ uses dio; everything else goes through
/// ApiClient (and repositories).
void main() {
  test('no folder outside lib/core/api imports dio', () {
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = file.path.replaceAll(r'\', '/');
      if (!path.endsWith('.dart') || path.startsWith('lib/core/api/')) continue;
      if (file.readAsStringSync().contains('package:dio/')) offenders.add(path);
    }
    expect(offenders, isEmpty);
  });
}
