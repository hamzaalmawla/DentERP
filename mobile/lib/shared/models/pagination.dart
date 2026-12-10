// The annotation on the factory is copied to the generated class (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'pagination.freezed.dart';
part 'pagination.g.dart';

/// The page envelope of a paginated list, such as `PatientPage` (GET /patients/):
/// `Paginated<PatientRow>`. GET /notifications/ adds the unread count: see `NotificationPage`.
@Freezed(genericArgumentFactories: true)
abstract class Paginated<T> with _$Paginated<T> {
  @JsonSerializable(
    fieldRename: FieldRename.snake,
    explicitToJson: true,
    genericArgumentFactories: true,
  )
  const factory Paginated({
    required int count,
    required String? next,
    required String? previous,
    required List<T> results,
  }) = _Paginated<T>;

  factory Paginated.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$PaginatedFromJson(json, fromJsonT);
}
