import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/shared/clinical/fdi.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';

void main() {
  group('Fdi.quadrants', () {
    test('permanent: 18→11, 21→28, 48→41, 31→38', () {
      expect(Fdi.quadrants(Dentition.permanent), [
        [18, 17, 16, 15, 14, 13, 12, 11],
        [21, 22, 23, 24, 25, 26, 27, 28],
        [48, 47, 46, 45, 44, 43, 42, 41],
        [31, 32, 33, 34, 35, 36, 37, 38],
      ]);
    });

    test('primary: 55→51, 61→65, 85→81, 71→75', () {
      expect(Fdi.quadrants(Dentition.primary), [
        [55, 54, 53, 52, 51],
        [61, 62, 63, 64, 65],
        [85, 84, 83, 82, 81],
        [71, 72, 73, 74, 75],
      ]);
    });
  });

  test('tooth numbers are classified by dentition', () {
    expect(Fdi.dentitionOf(16), Dentition.permanent);
    expect(Fdi.dentitionOf(38), Dentition.permanent);
    expect(Fdi.dentitionOf(55), Dentition.primary);
    expect(Fdi.dentitionOf(71), Dentition.primary);
    for (final invalid in [0, 10, 19, 49, 56, 66, 76, 86, 91]) {
      expect(Fdi.isValid(invalid), isFalse, reason: '$invalid');
      expect(Fdi.dentitionOf(invalid), isNull, reason: '$invalid');
    }
    expect(Fdi.quadrants(Dentition.permanent).expand((q) => q).length, 32);
    expect(Fdi.quadrants(Dentition.primary).expand((q) => q).length, 20);
  });

  group('toggleToothCode', () {
    test('adds several codes to one tooth and removes one', () {
      var findings = <ToothFinding>[];
      findings = toggleToothCode(findings, 16, 1);
      findings = toggleToothCode(findings, 16, 2);
      findings = toggleToothCode(findings, 26, 1);
      expect(codesOfTooth(findings, 16), {1, 2});
      expect(codesOfTooth(findings, 26), {1});

      findings = toggleToothCode(findings, 16, 1);
      expect(codesOfTooth(findings, 16), {2});
      expect(findings, hasLength(2));
    });

    test('works for primary teeth', () {
      final findings = toggleToothCode(const [], 54, 3);
      expect(findings, [const ToothFinding(tooth: 54, codeId: 3)]);
    });

    test('rejects a number that is not an FDI tooth', () {
      expect(() => toggleToothCode(const [], 19, 1), throwsArgumentError);
    });
  });
}
