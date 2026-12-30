import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The web build compiles `dart:io`, but its files and folders throw when they are used. So
/// nothing the browser runs may import it, or a package that works on a phone only (P2.11d).
void main() {
  const phoneOnly = [
    'dart:io',
    'dart:ffi',
    'dart:isolate',
    'package:path_provider/',
    'package:sqlite3/',
    'package:drift/native.dart',
  ];
  final directive = RegExp(r"^(?:import|export|part)\s+'([^']+)'([^;]*);", multiLine: true);
  final browserBranch = RegExp(r"if \(dart\.library\.js_interop\)\s*'([^']+)'");

  /// Every file of the app the browser runs, with what it imports from elsewhere.
  Map<String, List<String>> reach(String start) {
    final found = <String, List<String>>{};
    final open = [File(start).absolute.uri];
    while (open.isNotEmpty) {
      final uri = open.removeLast();
      if (found.containsKey('$uri')) continue;
      final others = found['$uri'] = [];
      for (final match in directive.allMatches(File.fromUri(uri).readAsStringSync())) {
        final target = browserBranch.firstMatch(match[2]!)?[1] ?? match[1]!;
        if (target.startsWith('dart:') || target.startsWith('package:')) {
          others.add(target);
        } else {
          open.add(uri.resolve(target));
        }
      }
    }
    return found;
  }

  test('nothing the browser runs needs a phone', () {
    final files = reach('lib/main.dart');

    expect(files.keys.where((f) => f.endsWith('/image_bytes_browser.dart')), hasLength(1));
    expect(files.keys.where((f) => f.endsWith('/browser_database.dart')), hasLength(1));
    // The login and the patient data are never in plain form in a browser (ADR-7ZADWZVWJH4CF).
    expect(files.keys.where((f) => f.endsWith('/browser_vault.dart')), hasLength(1));
    expect(files.keys.where((f) => f.endsWith('/device_vault.dart')), isEmpty);
    expect(files.length, greaterThan(100));
    expect([
      for (final MapEntry(:key, :value) in files.entries)
        for (final import in value)
          if (phoneOnly.any(import.startsWith)) '$key: $import',
    ], isEmpty);
  });
}
