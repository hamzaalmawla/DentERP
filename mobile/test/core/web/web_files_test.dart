import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The files of the web app that no compiler checks (P2.11c).
void main() {
  /// The folder of [package] at the version in pubspec.lock.
  Directory packageFolder(String package) {
    final config = File('.dart_tool/package_config.json').absolute;
    final packages = (jsonDecode(config.readAsStringSync()) as Map)['packages'] as List;
    final entry = packages.cast<Map<String, dynamic>>().firstWhere((p) => p['name'] == package);
    return Directory.fromUri(config.uri.resolve('${entry['rootUri']}/'));
  }

  test('the browser database files are the ones of the locked drift version', () {
    final drift = packageFolder('drift').path;
    const help = 'After a new drift version copy the file again (mobile/README.md, "Web").';

    expect(
      File('web/drift_worker.js').readAsBytesSync(),
      File('$drift/drift_worker.js').readAsBytesSync(),
      reason: help,
    );
    expect(
      File('web/sqlite3.wasm').readAsBytesSync(),
      File('$drift/extension/devtools/build/sqlite3.wasm').readAsBytesSync(),
      reason: help,
    );
  });

  test('the page is Arabic, right to left, and names no other server', () {
    final page = File('web/index.html').readAsStringSync();

    expect(page, contains('<html lang="ar" dir="rtl">'));
    for (final file in ['web/index.html', 'web/flutter_bootstrap.js', 'web/manifest.json']) {
      expect(File(file).readAsStringSync(), isNot(contains('://')), reason: file);
    }
  });

  test('the page has no inline script or style, which its security policy refuses', () {
    final page = File('web/index.html').readAsStringSync();

    for (final script in RegExp('<script[^>]*>').allMatches(page)) {
      expect(script[0], contains(' src="'));
    }
    expect(page, isNot(anyOf(contains('<style'), contains(' style="'), contains(' onload='))));
    for (final file in ['loading.js', 'loading.css']) {
      expect(page, contains('"$file"'));
      expect(File('web/$file').existsSync(), isTrue);
    }
  });

  test('the engine and the fallback fonts come from our server', () {
    final start = File('web/flutter_bootstrap.js').readAsStringSync();

    expect(start, contains('canvasKitBaseUrl: "canvaskit/"'));
    expect(start, contains('fontFallbackBaseUrl: "fallback-fonts/"'));
  });

  test('the page preloads nothing', () {
    // It would save one round trip, but Safari then loads the fonts twice, and at the second
    // opening the app and the engine again (docs/pwa-trial.md, section 6).
    expect(File('web/index.html').readAsStringSync(), isNot(contains('preload')));
  });

  test('the manifest installs the app under its own path, with icons that exist', () {
    final manifest =
        jsonDecode(File('web/manifest.json').readAsStringSync()) as Map<String, dynamic>;

    expect(manifest['display'], 'standalone');
    expect(manifest['dir'], 'rtl');
    // Relative, so the app works under the path nginx gives it (T-BWF811EGP9SXY).
    expect([manifest['start_url'], manifest['scope'], manifest['id']], everyElement('./'));
    final icons = (manifest['icons'] as List).cast<Map<String, dynamic>>();
    expect(icons.map((i) => i['sizes']), containsAll(['192x192', '512x512']));
    for (final icon in icons) {
      expect(File('web/${icon['src']}').existsSync(), isTrue, reason: '${icon['src']}');
    }
    expect(File('web/icons/apple-touch-icon.png').existsSync(), isTrue);
  });
}
