import 'package:freezed_annotation/freezed_annotation.dart';

/// The JSON settings of every response model: snake_case keys, nested models written as maps.
const apiJson = JsonSerializable(
  fieldRename: FieldRename.snake,
  explicitToJson: true,
);

/// The JSON settings of every request body: like [apiJson], and optional keys left out when
/// they are null, so a PATCH sends only what changed.
const requestJson = JsonSerializable(
  fieldRename: FieldRename.snake,
  explicitToJson: true,
  includeIfNull: false,
);

/// A `format: date` value (`2026-12-10`), read and written without a time.
class DateOnlyConverter implements JsonConverter<DateTime, String> {
  const DateOnlyConverter();

  @override
  DateTime fromJson(String json) => DateTime.parse(json);

  @override
  String toJson(DateTime object) {
    final y = object.year.toString().padLeft(4, '0');
    final m = object.month.toString().padLeft(2, '0');
    final d = object.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
