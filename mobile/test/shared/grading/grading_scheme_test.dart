import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/shared/grading/grading.dart';

import 'grading_fixtures.dart';

void main() {
  group('numeric scheme', () {
    test('a number inside the range, both ends included, is valid', () {
      for (final value in ['0', '5', '7.5', '10', '10.00']) {
        expect(
          isValidGrade(numeric0to10, Grade.numeric(value)),
          isTrue,
          reason: value,
        );
      }
    });

    test('a number outside the range or not a number is not valid', () {
      for (final value in ['-1', '10.01', '11', '', '.', 'abc']) {
        expect(
          isValidGrade(numeric0to10, Grade.numeric(value)),
          isFalse,
          reason: value,
        );
      }
      expect(isValidGrade(numeric0to10, const Grade.code('A')), isFalse);
    });

    test('an open end accepts any number on that side', () {
      const fromFive = GradingScheme(id: 9, type: GradingType.numeric, min: 5);
      expect(isValidGrade(fromFive, const Grade.numeric('9999')), isTrue);
      expect(isValidGrade(fromFive, const Grade.numeric('4.99')), isFalse);
    });

    test(
      'typing keeps the API format: four digits, two decimals, one point',
      () {
        expect(appendGradeKey('', '1'), '1');
        expect(appendGradeKey('', '.'), '0.');
        expect(appendGradeKey('7', '.'), '7.');
        expect(appendGradeKey('7.', '.'), '7.');
        expect(appendGradeKey('7.5', '2'), '7.52');
        expect(appendGradeKey('7.52', '9'), '7.52');
        expect(appendGradeKey('1234', '5'), '1234');
        expect(appendGradeKey('0', '5'), '5');
        expect(removeLastGradeKey('7.5'), '7.');
        expect(removeLastGradeKey(''), '');
      },
    );
  });

  group('code scheme', () {
    test('one of the codes is valid, letters compared without case', () {
      expect(isValidGrade(letterCodes, const Grade.code('B')), isTrue);
      expect(isValidGrade(letterCodes, const Grade.code('b')), isTrue);
    });

    test('a code that is not in the scheme, or none, is not valid', () {
      expect(isValidGrade(letterCodes, const Grade.code('E')), isFalse);
      expect(isValidGrade(letterCodes, const Grade.code('')), isFalse);
      expect(isValidGrade(letterCodes, const Grade.numeric('1')), isFalse);
    });
  });

  group('pass / fail scheme', () {
    test('pass and fail are valid', () {
      expect(isValidGrade(passFail, Grade.pass), isTrue);
      expect(isValidGrade(passFail, Grade.fail), isTrue);
      expect(Grade.pass.code, 'pass');
      expect(Grade.fail.code, 'fail');
    });

    test('anything else is not valid', () {
      expect(isValidGrade(passFail, const Grade.code('A')), isFalse);
      expect(isValidGrade(passFail, const Grade.code('')), isFalse);
    });
  });

  test('a scheme of an unknown type accepts no grade', () {
    const unknown = GradingScheme(id: 4, type: GradingType.unknown);
    expect(isValidGrade(unknown, Grade.pass), isFalse);
    expect(isValidGrade(unknown, const Grade.numeric('1')), isFalse);
  });

  test('a scheme reads the backend fields; a new type reads as unknown', () {
    final scheme = GradingScheme.fromJson({
      'id': 1,
      'type': 'numeric',
      'min_value': '0.00',
      'max_value': '10.00',
      'codes': <String>[],
    });
    expect(scheme, numeric0to10);
    expect(
      GradingScheme.fromJson({
        'id': 2,
        'type': 'code',
        'codes': ['A', 'B'],
      }),
      const GradingScheme(id: 2, type: GradingType.code, codes: ['A', 'B']),
    );
    expect(
      GradingScheme.fromJson({'id': 3, 'type': 'stars', 'codes': <String>[]})
          .type,
      GradingType.unknown,
    );
  });

  test('a scheme without its type or codes is refused', () {
    expect(
      () =>
          GradingScheme.fromJson({'id': 5, 'type': null, 'codes': <String>[]}),
      throwsA(isA<TypeError>()),
    );
    expect(
      () => GradingScheme.fromJson({'id': 5, 'type': 'code', 'codes': null}),
      throwsA(isA<TypeError>()),
    );
  });

  test('toJson writes the scheme back as GET /lookups/ sends it', () {
    const wire = <String, dynamic>{
      'id': 1,
      'type': 'numeric',
      'min_value': '0.00',
      'max_value': '12.50',
      'codes': <String>[],
    };

    expect(GradingScheme.fromJson(wire).toJson(), wire);
    expect(
      GradingScheme.fromJson({
        'id': 2,
        'type': 'code',
        'min_value': null,
        'max_value': null,
        'codes': ['A', 'B'],
      }).toJson(),
      {
        'id': 2,
        'type': 'code',
        'min_value': null,
        'max_value': null,
        'codes': ['A', 'B'],
      },
    );
  });
}
