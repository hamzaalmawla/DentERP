import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:nanopix_bridge_client/nanopix_bridge_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/sensor/model/sensor_repository.dart';
import 'package:spu_dental/features/sensor/viewmodel/sensor_providers.dart';
import 'package:spu_dental/shared/models/sensor_bridges.dart';

import '../../../packages/nanopix_bridge_client/test/fake_bridge.dart' show row;

/// One row of GET /sensor-bridges/.
Map<String, Object?> bridgeJson({
  int clinicId = 5,
  String sensorNumber = '7',
  String nameAr = 'عيادة اللبية',
  String nameEn = 'Endodontics clinic',
  String pairingCode = 'TEST-CODE-0001',
}) => {
  'clinic_id': clinicId,
  'clinic_number': '$clinicId',
  'clinic_name_ar': nameAr,
  'clinic_name_en': nameEn,
  'sensor_number': sensorNumber,
  'pairing_code': pairingCode,
};

final bridgeA = SensorBridge.fromJson(bridgeJson());
final bridgeB = SensorBridge.fromJson(
  bridgeJson(
    clinicId: 6,
    sensorNumber: '8',
    nameAr: 'عيادة التشخيص',
    nameEn: 'Diagnosis clinic',
  ),
);

/// A real 1x1 PNG.
final Uint8List pngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

/// A repository without a bridge or a server.
class FakeSensorRepository implements SensorRepository {
  FakeSensorRepository(this.allowed);

  /// What the server answers.
  List<SensorBridge> allowed;
  ApiError? checkError;
  BridgeErrorCode? connectError;
  BridgeErrorCode? openError;

  /// The rows each clinic's PC has.
  Map<String, List<Map<String, Object?>>> rows = {};

  int checks = 0;
  int clears = 0;
  bool access = true;
  final connected = <SensorBridge>[];
  final sent = <Map<String, Object?>>[];

  @override
  final ValueNotifier<List<SensorBridge>?> bridges = ValueNotifier(null);
  @override
  final ValueNotifier<BridgeConnectionState> connection = ValueNotifier(
    BridgeConnectionState.unpaired,
  );
  @override
  late final WaitList waitList = WaitList(
    send: (message) {
      sent.add(message);
      return connection.value == BridgeConnectionState.connected;
    },
    save: (_, _) {},
  );

  @override
  Future<bool> hasAccess() async => access;

  @override
  Future<void> check() async {
    checks++;
    if (checkError case final error?) {
      await clear();
      throw error;
    }
    if (allowed.isEmpty) await clear();
    bridges.value = List.of(allowed);
  }

  @override
  Future<void> connect(SensorBridge bridge) async {
    connected.add(bridge);
    if (connectError case final code?) throw BridgeException(code);
    waitList.open(bridge.sensorNumber);
    connection.value = BridgeConnectionState.connected;
    show(bridge, rows[bridge.sensorNumber] ?? const []);
  }

  /// The PC of [bridge] sends its whole list.
  void show(SensorBridge bridge, List<Map<String, Object?>> entries) =>
      waitList.handle({'type': 'waitlist_snapshot', 'entries': entries});

  @override
  void disconnect() => connection.value = BridgeConnectionState.stopped;

  @override
  Future<Uint8List> preview(WaitImage image) async => pngBytes;

  @override
  Future<Uint8List> open(WaitImage image) async {
    if (openError case final code?) throw BridgeException(code);
    return pngBytes;
  }

  @override
  void remove(
    WaitEntry entry, {
    void Function(BridgeException error)? onError,
  }) => waitList.remove(entry, onError: onError);

  @override
  Future<void> clear() async {
    clears++;
    waitList.clear();
    connection.value = BridgeConnectionState.unpaired;
    bridges.value = null;
  }
}

/// Clinic 7 with two patients: the newest row has the newest image.
FakeSensorRepository seated() => FakeSensorRepository([bridgeA])
  ..rows = {
    '7': [
      row('old', name: 'Patient Old', images: {'e1': '08:00'}),
      row('new', name: 'Patient New', images: {'e2': '09:00', 'e3': '09:30'}),
    ],
  };

List<Override> sensorOverrides(
  SensorRepository repository, {
  bool supported = true,
}) => [
  sensorSupportedProvider.overrideWithValue(supported),
  sensorRepositoryProvider.overrideWithValue(repository),
];
