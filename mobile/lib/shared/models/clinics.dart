// @apiJson / @requestJson on a freezed factory is copied to the generated class, where
// json_serializable reads it; the analyzer flags it on a constructor (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';
import 'json_config.dart';

part 'clinics.freezed.dart';
part 'clinics.g.dart';

/// `ClinicWithChairs`: GET /clinics/ (chairs with ?with=chair_status).
@freezed
abstract class ClinicWithChairs with _$ClinicWithChairs {
  @apiJson
  const factory ClinicWithChairs({
    required int id,
    required String number,
    required String name,
    @JsonKey(unknownEnumValue: ClinicType.unknown) required ClinicType type,
    required int? departmentId,
    required String building,
    required String floor,
    int? chairsInService,
    int? chairsOutOfService,
    List<Chair>? chairs,
  }) = _ClinicWithChairs;

  factory ClinicWithChairs.fromJson(Map<String, dynamic> json) =>
      _$ClinicWithChairsFromJson(json);
}

/// `MyClinic`: GET /clinics/mine/, a clinic the supervisor works in.
@freezed
abstract class MyClinic with _$MyClinic {
  @apiJson
  const factory MyClinic({
    required int id,
    required String number,
    required String name,
    @JsonKey(unknownEnumValue: ClinicType.unknown) required ClinicType type,
  }) = _MyClinic;

  factory MyClinic.fromJson(Map<String, dynamic> json) =>
      _$MyClinicFromJson(json);
}

/// `Chair`.
@freezed
abstract class Chair with _$Chair {
  @apiJson
  const factory Chair({
    required int id,
    required int number,
    @JsonKey(unknownEnumValue: ChairStatus.unknown) required ChairStatus status,
  }) = _Chair;

  factory Chair.fromJson(Map<String, dynamic> json) => _$ChairFromJson(json);
}

/// `ChairStatusRequest`: POST /chairs/{id}/status/ body.
@freezed
abstract class ChairStatusRequest with _$ChairStatusRequest {
  @requestJson
  const factory ChairStatusRequest({
    @JsonKey(unknownEnumValue: ChairStatus.unknown) required ChairStatus status,
    required String reason,
  }) = _ChairStatusRequest;

  factory ChairStatusRequest.fromJson(Map<String, dynamic> json) =>
      _$ChairStatusRequestFromJson(json);
}

/// `ChairStatusResult`: POST /chairs/{id}/status/.
@freezed
abstract class ChairStatusResult with _$ChairStatusResult {
  @apiJson
  const factory ChairStatusResult({
    required int id,
    required int clinicId,
    required int number,
    required String displayName,
    @JsonKey(unknownEnumValue: ChairStatus.unknown) required ChairStatus status,
    required String statusReason,
    required DateTime? statusSince,
  }) = _ChairStatusResult;

  factory ChairStatusResult.fromJson(Map<String, dynamic> json) =>
      _$ChairStatusResultFromJson(json);
}
