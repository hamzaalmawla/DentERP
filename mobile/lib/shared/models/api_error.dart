// @apiJson / @requestJson on a freezed factory is copied to the generated class, where
// json_serializable reads it; the analyzer flags it on a constructor (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import 'json_config.dart';

part 'api_error.freezed.dart';
part 'api_error.g.dart';

/// `Error`: The error body of every endpoint.
@freezed
abstract class ApiErrorBody with _$ApiErrorBody {
  @apiJson
  const factory ApiErrorBody({
    required String code,
    required String message,
    required Map<String, Object?> details,
  }) = _ApiErrorBody;

  factory ApiErrorBody.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorBodyFromJson(json);
}
