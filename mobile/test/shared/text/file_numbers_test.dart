import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/text/file_numbers.dart';

import 'drawn_order.dart';

const _number = '2026-000013';

/// Every text of the app with a file number: how it is built and how it reads.
final _texts = <String, (String Function(AppLocalizations), {String ar, String en})>{
  'casesFileNo': ((l) => l.casesFileNo(_number), ar: 'ملف $_number', en: 'File $_number'),
  'studentHomePatient': (
    (l) => l.studentHomePatient('ليلى حداد', _number),
    ar: 'ليلى حداد · $_number',
    en: 'ليلى حداد · $_number',
  ),
  'patientsFileNo': ((l) => l.patientsFileNo(_number), ar: 'ملف $_number', en: 'File $_number'),
  'approvalsPatient': (
    (l) => l.approvalsPatient('ليلى حداد', _number),
    ar: 'ليلى حداد · $_number',
    en: 'ليلى حداد · $_number',
  ),
  'approvalsReviewFileNo': (
    (l) => l.approvalsReviewFileNo(_number),
    ar: 'ملف $_number',
    en: 'File $_number',
  ),
  'diagnosisQueueFileNo': (
    (l) => l.diagnosisQueueFileNo(_number),
    ar: 'الإضبارة $_number',
    en: 'File $_number',
  ),
  'referralsPatient': (
    (l) => l.referralsPatient('ليلى حداد', _number),
    ar: 'ليلى حداد · $_number',
    en: 'ليلى حداد · $_number',
  ),
  'stepReviewFileNo': ((l) => l.stepReviewFileNo(_number), ar: 'ملف $_number', en: 'File $_number'),
  'transferFileNo': ((l) => l.transferFileNo(_number), ar: 'الملف $_number', en: 'File $_number'),
};

String _withoutIsolates(String text) => text.replaceAll(RegExp('[\u2068\u2069]'), '');

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('the app\'s own texts', () {
    _texts.forEach((key, text) {
      final (build, ar: arabic, en: english) = text;

      test('test_nfr08_${key}_draws_the_file_number_in_order', () {
        expectFileNumberDrawnInOrder(build(ar), _number);
        expectFileNumberDrawnInOrder(build(en), _number, direction: TextDirection.ltr);
        // Joined to more text, as the patient record and the reviews do.
        expectFileNumberDrawnInOrder('${build(ar)} · أنثى · 34 سنة', _number);
      });

      test('test_nfr08_${key}_reads_the_same_as_before', () {
        expect(_withoutIsolates(build(ar)), arabic);
        expect(_withoutIsolates(build(en)), english);
      });
    });

    test('test_nfr08_every_text_with_a_file_number_isolates_it', () {
      final withNumber = <String>{};
      final fragments = Directory('l10n')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.arb'));
      for (final file in fragments) {
        final content = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
        content.forEach((key, value) {
          if (value is! String || !value.contains('{fileNo}')) return;
          withNumber.add(key);
          expect(value, contains('\u2068{fileNo}\u2069'), reason: '$key in ${file.path}');
        });
      }
      // A new text joins the list above, so its drawn order is checked too.
      expect(withNumber, _texts.keys.toSet());
    });
  });

  group('isolateFileNumbers', () {
    test('test_nfr08_server_text_draws_the_file_number_in_order', () {
      const text = 'نُقل المريض ذو الملف $_number إلى طالب آخر: سفر';
      final shown = isolateFileNumbers(text);

      expectFileNumberDrawnInOrder(shown, _number);
      expect(_withoutIsolates(shown), text);
    });

    test('test_nfr08_every_file_number_in_a_text_is_isolated', () {
      expect(
        isolateFileNumbers('2026-000013, 2027-1000001'),
        '\u20682026-000013\u2069, \u20682027-1000001\u2069',
      );
    });

    test('test_nfr08_other_numbers_and_texts_are_unchanged', () {
      for (final text in [
        '',
        'وافق مشرفك على الخطوة.',
        '2026-2027',
        '12026-000013',
        '2026-12-28',
      ]) {
        expect(isolateFileNumbers(text), text);
      }
    });
  });
}
