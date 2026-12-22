import 'dart:convert';

/// Decodes a JSON object, or returns null. It never throws: a [FormatException] quotes the text
/// it could not read, which here can hold a token or a patient's name.
Map<String, Object?>? decodeObject(String text) {
  try {
    return asObject(jsonDecode(text));
  } on FormatException {
    return null;
  }
}

Map<String, Object?>? asObject(Object? value) =>
    value is Map<String, Object?> ? value : null;

String? asString(Object? value) => value is String ? value : null;

DateTime? asDate(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;
