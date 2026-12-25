import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nanopix_bridge_client/nanopix_bridge_client.dart';

import '../../../shared/models/sensor_bridges.dart';

/// The sensor bridges the server last allowed [userId] to use, and when it said so.
class SensorAccess {
  const SensorAccess({
    required this.userId,
    required this.confirmedAt,
    required this.bridges,
  });

  final int userId;
  final DateTime confirmedAt;
  final List<SensorBridge> bridges;

  String encode() => jsonEncode({
    'user_id': userId,
    'confirmed_at': confirmedAt.toUtc().toIso8601String(),
    'bridges': [for (final bridge in bridges) bridge.toJson()],
  });

  /// Reads [encode]'s text; null when it is missing or damaged.
  static SensorAccess? tryDecode(String? text) {
    if (text == null) return null;
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      return SensorAccess(
        userId: json['user_id'] as int,
        confirmedAt: DateTime.parse(json['confirmed_at'] as String),
        bridges: [
          for (final bridge in json['bridges'] as List<Object?>)
            SensorBridge.fromJson(bridge! as Map<String, dynamic>),
        ],
      );
    } on Object {
      return null; // never the text: it holds pairing codes
    }
  }
}

/// What the app keeps of a clinic's sensor bridge (BR-16). The session token and the pairing
/// codes are in the platform's secure storage. The list holds patients' names and the previews
/// are their X-rays: they stay in memory and are never written to the phone.
class SecureSensorStore implements BridgeStore {
  SecureSensorStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const sessionKey = 'sensor.session';
  static const accessKey = 'sensor.access';

  final FlutterSecureStorage _storage;
  String? _list;
  final Map<String, Uint8List> _previews = {};

  Future<SensorAccess?> readAccess() async =>
      SensorAccess.tryDecode(await _storage.read(key: accessKey));

  Future<void> writeAccess(SensorAccess access) =>
      _storage.write(key: accessKey, value: access.encode());

  Future<void> clearAccess() => _storage.delete(key: accessKey);

  @override
  Future<BridgeCredentials?> readCredentials() async =>
      BridgeCredentials.tryDecode(await _storage.read(key: sessionKey));

  @override
  Future<void> writeCredentials(BridgeCredentials credentials) =>
      _storage.write(key: sessionKey, value: credentials.encode());

  @override
  Future<String?> readList() async => _list;

  @override
  Future<void> writeList(String json) async => _list = json;

  @override
  Future<Uint8List?> readPreview(String exportId) async => _previews[exportId];

  @override
  Future<void> writePreview(String exportId, Uint8List bytes) async =>
      _previews[exportId] = bytes;

  @override
  Future<void> keepOnlyPreviews(Set<String> exportIds) async =>
      _previews.removeWhere((id, _) => !exportIds.contains(id));

  @override
  Future<void> clear() async {
    _list = null;
    _previews.clear();
    await _storage.delete(key: sessionKey);
  }
}
