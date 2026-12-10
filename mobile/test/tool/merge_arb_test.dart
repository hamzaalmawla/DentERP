import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/arb_merger.dart';

void main() {
  late Directory root;
  late Directory source;

  setUp(() {
    root = Directory.systemTemp.createTempSync('merge_arb_test');
    source = Directory('${root.path}/l10n')..createSync();
  });

  tearDown(() => root.deleteSync(recursive: true));

  void fragment(String path, Map<String, Object?> content) {
    File('${source.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(content));
  }

  Matcher failsWith(String text) => throwsA(
        isA<ArbMergeException>().having((e) => e.problems.join('\n'), 'problems', contains(text)),
      );

  test('merges fragments of every feature into one file per language', () {
    fragment('app/app_ar.arb', {'appTitle': 'عيادات', '@appTitle': {'description': 'd'}});
    fragment('app/app_en.arb', {'appTitle': 'Clinics', '@appTitle': {'description': 'd'}});
    fragment('auth/login/login_ar.arb', {'login': 'دخول'});
    fragment('auth/login/login_en.arb', {'login': 'Log in'});

    final out = Directory('${root.path}/out');
    final written = writeMergedArb(source, out);

    expect(written.map((f) => f.uri.pathSegments.last), ['app_ar.arb', 'app_en.arb']);
    final ar = jsonDecode(File('${out.path}/app_ar.arb').readAsStringSync()) as Map<String, Object?>;
    final en = jsonDecode(File('${out.path}/app_en.arb').readAsStringSync()) as Map<String, Object?>;
    expect(ar.keys, ['@@locale', 'appTitle', '@appTitle', 'login']);
    expect(ar['@@locale'], 'ar');
    expect(ar['login'], 'دخول');
    expect(en['@@locale'], 'en');
    expect(en['appTitle'], 'Clinics');
  });

  test('fails on a key defined twice in one language', () {
    fragment('a/a_ar.arb', {'save': 'حفظ'});
    fragment('a/a_en.arb', {'save': 'Save'});
    fragment('b/b_ar.arb', {'save': 'حفظ'});
    fragment('b/b_en.arb', {'save': 'Save'});

    expect(() => mergeArbFragments(source), failsWith('key "save" is already defined in a/a_ar.arb'));
  });

  test('fails on a key missing in Arabic', () {
    fragment('a/a_ar.arb', {'save': 'حفظ'});
    fragment('a/a_en.arb', {'save': 'Save', 'cancel': 'Cancel'});

    expect(() => mergeArbFragments(source), failsWith('a/a_ar.arb: key "cancel" is missing'));
  });

  test('fails on a key missing in English', () {
    fragment('a/a_ar.arb', {'save': 'حفظ', 'cancel': 'إلغاء'});
    fragment('a/a_en.arb', {'save': 'Save'});

    expect(() => mergeArbFragments(source), failsWith('a/a_en.arb: key "cancel" is missing'));
  });

  test('fails on a fragment without its partner language', () {
    fragment('a/a_ar.arb', {'save': 'حفظ'});

    expect(() => mergeArbFragments(source), failsWith('a/a_en.arb is missing'));
  });

  test('fails on invalid JSON and on badly named files', () {
    File('${source.path}/a/a_ar.arb')
      ..createSync(recursive: true)
      ..writeAsStringSync('{not json');
    fragment('a/a_en.arb', {'save': 'Save'});
    fragment('b/b_fr.arb', {'save': 'Enregistrer'});

    expect(
      () => mergeArbFragments(source),
      throwsA(
        isA<ArbMergeException>()
            .having((e) => e.problems.join('\n'), 'problems', contains('a/a_ar.arb: invalid JSON'))
            .having((e) => e.problems.join('\n'), 'problems', contains('b/b_fr.arb: name must end in')),
      ),
    );
  });

  test('fails when there are no fragments', () {
    expect(() => mergeArbFragments(source), failsWith('no ARB fragments found'));
  });

  test("the app's own fragments merge cleanly", () {
    final merged = mergeArbFragments(Directory('l10n'));
    expect(merged['ar']!.keys, merged['en']!.keys);
  });
}
