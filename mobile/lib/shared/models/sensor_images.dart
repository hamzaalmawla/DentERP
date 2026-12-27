// @apiJson / @requestJson on a freezed factory is copied to the generated class, where
// json_serializable reads it; the analyzer flags it on a constructor (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import 'json_config.dart';

part 'sensor_images.freezed.dart';
part 'sensor_images.g.dart';

/// `SensorImage`: GET /sensor-images/ (ST-16, SV-16, BR-16). [label] is the name the image was
/// exported under, usually the patient's: keep it in memory only. The links work until
/// [expiresAt].
@freezed
abstract class SensorImage with _$SensorImage {
  @apiJson
  const factory SensorImage({
    required int id,
    required int clinicId,
    required String label,
    required DateTime exportedAt,
    required DateTime receivedAt,
    required String url,
    required String thumbnailUrl,
    required DateTime expiresAt,
  }) = _SensorImage;

  factory SensorImage.fromJson(Map<String, dynamic> json) =>
      _$SensorImageFromJson(json);
}

/// `TakeSensorImageRequest`: POST /sensor-images/{id}/attach/ body.
@freezed
abstract class TakeSensorImageRequest with _$TakeSensorImageRequest {
  @requestJson
  const factory TakeSensorImageRequest({required int patientId}) =
      _TakeSensorImageRequest;

  factory TakeSensorImageRequest.fromJson(Map<String, dynamic> json) =>
      _$TakeSensorImageRequestFromJson(json);
}
