// @apiJson / @requestJson on a freezed factory is copied to the generated class, where
// json_serializable reads it; the analyzer flags it on a constructor (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import 'json_config.dart';

part 'sensor_bridges.freezed.dart';
part 'sensor_bridges.g.dart';

/// `SensorBridge`: GET /sensor-bridges/ (ST-16, SV-16, BR-16). The app finds the clinic's
/// Nanopix Bridge on the Wi-Fi by [sensorNumber] and pairs with [pairingCode], which is a
/// secret: keep it in secure storage and never log it.
@freezed
abstract class SensorBridge with _$SensorBridge {
  @apiJson
  const factory SensorBridge({
    required int clinicId,
    required String clinicNumber,
    required String clinicNameAr,
    required String clinicNameEn,
    required String sensorNumber,
    required String pairingCode,
  }) = _SensorBridge;

  factory SensorBridge.fromJson(Map<String, dynamic> json) =>
      _$SensorBridgeFromJson(json);
}
