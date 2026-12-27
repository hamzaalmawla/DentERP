import 'package:flutter/foundation.dart';

/// The kinds of grading scheme (SRS section 4). `json` is the value on the wire;
/// a kind added on the server later reads as [unknown].
enum GradingType {
  numeric('numeric'),
  code('code'),
  passFail('pass_fail'),
  unknown('unknown');

  const GradingType(this.json);

  final String json;

  static GradingType fromJson(Object? value) => GradingType.values.firstWhere(
    (t) => t.json == value,
    orElse: () => GradingType.unknown,
  );
}

/// A grading scheme as the super admin configures it: a number from [min] to
/// [max] (an end that is `null` is open), one of [codes], or pass / fail.
@immutable
class GradingScheme {
  const GradingScheme({
    required this.id,
    required this.type,
    this.min,
    this.max,
    this.codes = const [],
  });

  /// Reads the backend's fields (`type`, `min_value`, `max_value`, `codes`);
  /// the numbers may come as decimal strings. `type` and `codes` are always
  /// sent (`GET /lookups/`, P1.15), so a null one is refused like in the
  /// generated models; a type the app does not know yet reads as unknown.
  factory GradingScheme.fromJson(Map<String, dynamic> json) => GradingScheme(
    id: json['id'] as int,
    type: GradingType.fromJson(json['type'] as String),
    min: _number(json['min_value']),
    max: _number(json['max_value']),
    codes: [for (final c in json['codes'] as List) c as String],
  );

  final int id;
  final GradingType type;
  final num? min;
  final num? max;
  final List<String> codes;

  /// The scheme as `GET /lookups/` sends it (P1.15): the range as decimal strings with two
  /// places, like the server's.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'type': type.json,
    'min_value': min?.toStringAsFixed(2),
    'max_value': max?.toStringAsFixed(2),
    'codes': codes,
  };

  static num? _number(Object? value) => switch (value) {
    num n => n,
    String s => num.tryParse(s),
    _ => null,
  };

  @override
  bool operator ==(Object other) =>
      other is GradingScheme &&
      other.id == id &&
      other.type == type &&
      other.min == min &&
      other.max == max &&
      listEquals(other.codes, codes);

  @override
  int get hashCode => Object.hash(id, type, min, max, Object.hashAll(codes));
}

/// A grade as the step approval sends it: [value] (`grade_value`) for a numeric
/// scheme, [code] (`grade_code`) for codes and pass / fail.
@immutable
class Grade {
  const Grade.numeric(String this.value) : code = '';

  const Grade.code(this.code) : value = null;

  static const pass = Grade.code(passCode);
  static const fail = Grade.code(failCode);

  static const passCode = 'pass';
  static const failCode = 'fail';

  final String? value;
  final String code;

  @override
  bool operator ==(Object other) =>
      other is Grade && other.value == value && other.code == code;

  @override
  int get hashCode => Object.hash(value, code);

  @override
  String toString() => value != null ? 'Grade($value)' : 'Grade($code)';
}

/// Whether [grade] fits [scheme], by the same rule as the server (`invalid_grade`
/// otherwise): a number inside the range, ends included; one of the codes,
/// letters compared without case; or pass / fail.
bool isValidGrade(GradingScheme scheme, Grade grade) {
  switch (scheme.type) {
    case GradingType.numeric:
      final number = grade.value == null ? null : num.tryParse(grade.value!);
      return number != null &&
          number.isFinite &&
          (scheme.min == null || number >= scheme.min!) &&
          (scheme.max == null || number <= scheme.max!);
    case GradingType.code:
      final given = grade.code.trim().toLowerCase();
      return given.isNotEmpty &&
          grade.value == null &&
          scheme.codes.any((c) => c.toLowerCase() == given);
    case GradingType.passFail:
      final given = grade.code.trim().toLowerCase();
      return grade.value == null &&
          (given == Grade.passCode || given == Grade.failCode);
    case GradingType.unknown:
      return false;
  }
}

/// Most digits before and after the point the API takes (`grade_value`).
const gradeIntegerDigits = 4;
const gradeDecimalDigits = 2;

/// [text] after pressing [key] (a digit or `.`) on the number pad. A key that
/// would break the API format (four digits, two decimals, one point) is ignored.
String appendGradeKey(String text, String key) {
  if (key == '.') {
    if (text.contains('.')) return text;
    return text.isEmpty ? '0.' : '$text.';
  }
  final point = text.indexOf('.');
  if (point < 0) {
    if (text == '0') return key;
    if (text.length >= gradeIntegerDigits) return text;
  } else if (text.length - point - 1 >= gradeDecimalDigits) {
    return text;
  }
  return '$text$key';
}

/// [text] with its last character removed.
String removeLastGradeKey(String text) =>
    text.isEmpty ? text : text.substring(0, text.length - 1);

/// [value] as shown in a range: without trailing zeros (`10`, `7.5`).
String formatGradeBound(num value) {
  if (value == value.truncate()) return value.truncate().toString();
  return value.toString();
}

/// The grades of [scheme] offered as one tap each: up to eight from the highest down, where
/// a normal grade lies. None when every whole grade has a single digit (the pad is as fast)
/// or when an end of the range is open. The step follows the range: 1 up to 20, 2 up to 40,
/// 5 up to 100, 10 up to 200.
List<String> quickGrades(GradingScheme scheme) {
  final (min, max) = (scheme.min, scheme.max);
  if (scheme.type != GradingType.numeric || min == null || max == null) {
    return const [];
  }
  if (max < 10) return const [];
  final span = max - min;
  var step = 1;
  for (final factor in [2, 5, 10, 20, 50, 100]) {
    if (span > step * 20) step = factor;
  }
  return [
    if (max != max.truncate()) formatGradeBound(max),
    for (var g = max.truncate() ~/ step * step; g >= min; g -= step) '$g',
  ].take(8).toList();
}
