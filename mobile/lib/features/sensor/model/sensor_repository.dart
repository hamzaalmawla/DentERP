import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nanopix_bridge_client/nanopix_bridge_client.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_error.dart';
import '../../../shared/models/sensor_bridges.dart';
import 'sensor_store.dart';

/// The X-ray sensor images of a clinic (ST-16, SV-16, BR-16): which bridges the server lets
/// me use, and the image list of the one I am connected to.
abstract class SensorRepository {
  /// The bridges I may use now: a seated student's clinic, a supervisor's clinics. Null until
  /// the first [check].
  ValueListenable<List<SensorBridge>?> get bridges;

  /// The state of the connection to the clinic's PC.
  ValueListenable<BridgeConnectionState> get connection;

  /// The image list, newest first.
  WaitList get waitList;

  /// Whether the phone keeps anything of a bridge, so that [check] has something to end.
  Future<bool> hasAccess();

  /// Asks the server which bridges I may use. When mine is no longer among them, the
  /// connection, the list and everything kept are gone (BR-16). Throws an `ApiError`.
  Future<void> check();

  /// Connects to the PC of [bridge], pairing when needed. Throws a [BridgeException].
  Future<void> connect(SensorBridge bridge);

  /// Closes the connection; the session is kept for the next [connect].
  void disconnect();

  /// The JPEG preview of [image]. Throws a [BridgeException].
  Future<Uint8List> preview(WaitImage image);

  /// [image] as the upload queue can take it: the exported file when it is a JPEG or PNG, else
  /// its preview. Throws a [BridgeException].
  Future<Uint8List> open(WaitImage image);

  /// Takes [entry], with all its images, off the clinic's list.
  void remove(WaitEntry entry, {void Function(BridgeException error)? onError});

  /// Ends the access and deletes everything kept from it, as at logout.
  Future<void> clear();
}

/// [SensorRepository] on the API and the client of Nanopix Bridge.
class BridgeSensorRepository implements SensorRepository {
  BridgeSensorRepository({
    required this._api,
    required this._store,
    required this._userId,
    BridgeClient? client,
    this._clock = DateTime.now,
  }) : _client =
           client ??
           BridgeClient(store: _store, platform: defaultTargetPlatform.name);

  /// How long the server's last answer counts while the server cannot be reached: the image
  /// list must work on the clinic's Wi-Fi alone. Longer than a session. To be confirmed by the
  /// clinic.
  static const offlineLimit = Duration(hours: 2);

  final ApiClient _api;
  final SecureSensorStore _store;

  /// The user who is logged in now; null when that is not known.
  final Future<int?> Function() _userId;
  final BridgeClient _client;
  final DateTime Function() _clock;

  final ValueNotifier<List<SensorBridge>?> _bridges = ValueNotifier(null);

  /// Changes with [clear], so an answer that arrives after it is not used.
  int _round = 0;

  /// The bridge last connected to.
  SensorBridge? _current;

  /// Whether a screen shows the list, so a connect that ends after it closed is undone.
  bool _wanted = false;

  @override
  ValueListenable<List<SensorBridge>?> get bridges => _bridges;

  @override
  ValueListenable<BridgeConnectionState> get connection => _client.state;

  @override
  WaitList get waitList => _client.waitList;

  @override
  Future<bool> hasAccess() async =>
      (_bridges.value?.isNotEmpty ?? false) ||
      await _readAccess() != null ||
      await _hasSession();

  Future<bool> _hasSession() async {
    try {
      return await _store.readCredentials() != null;
    } on Object {
      return true; // unreadable: let the next check decide
    }
  }

  @override
  Future<void> check() async {
    final round = _round;
    final userId = await _userId();
    if (round != _round) return;
    if (userId == null) return clear();
    final List<SensorBridge> allowed;
    try {
      final rows = await _api.get('sensor-bridges/');
      allowed = [
        for (final row in rows! as List<Object?>)
          SensorBridge.fromJson(row! as Map<String, dynamic>),
      ];
    } on ApiError catch (error) {
      if (round != _round) return;
      final kept = _offline.contains(error.code) ? await _readAccess() : null;
      if (round != _round) return;
      if (kept != null && kept.userId == userId && _isRecent(kept)) {
        await _allow(kept.bridges);
        return;
      }
      await clear();
      rethrow;
    }
    if (round != _round) return;
    // The user may have changed while the server was answering.
    if (await _userId() != userId) return clear();
    if (round != _round) return;
    if (allowed.isEmpty) {
      await clear();
      _bridges.value = const [];
      return;
    }
    await _allow(allowed);
    if (round != _round) return;
    try {
      await _store.writeAccess(
        SensorAccess(userId: userId, confirmedAt: _clock(), bridges: allowed),
      );
    } on Object {
      // Only the use without internet is lost.
    }
    // Cleared while it was being written.
    if (round != _round) await _store.clearAccess();
  }

  static const _offline = {
    ApiError.networkError,
    ApiError.timeout,
    ApiError.serverError,
  };

  bool _isRecent(SensorAccess access) {
    final age = _clock().difference(access.confirmedAt);
    // A negative age: the phone's clock was set back.
    return !age.isNegative && age <= offlineLimit;
  }

  Future<SensorAccess?> _readAccess() async {
    try {
      return await _store.readAccess();
    } on Object {
      return null;
    }
  }

  Future<void> _allow(List<SensorBridge> allowed) async {
    final current = _current;
    Future<void>? cleared;
    if (current != null && !allowed.contains(current)) {
      _current = null;
      cleared = _client.clear();
    }
    _bridges.value = List.unmodifiable(allowed);
    await cleared;
  }

  @override
  Future<void> connect(SensorBridge bridge) async {
    if (!(_bridges.value ?? const <SensorBridge>[]).contains(bridge)) {
      throw const BridgeException(BridgeErrorCode.notPaired);
    }
    final round = _round;
    _current = bridge;
    _wanted = true;
    bool isStale() => round != _round || _current != bridge || !_wanted;
    final number = bridge.sensorNumber;
    if (await _client.start(number)) {
      if (!_wanted) _client.stop();
      return;
    }
    if (isStale()) throw const BridgeException(BridgeErrorCode.notPaired);
    final found = await _client.find(number);
    if (isStale()) throw const BridgeException(BridgeErrorCode.notPaired);
    if (found == null) throw const BridgeException(BridgeErrorCode.unreachable);
    await _client.pair(found, pairingCode: bridge.pairingCode);
  }

  @override
  void disconnect() {
    _wanted = false;
    _client.stop();
  }

  @override
  Future<Uint8List> preview(WaitImage image) => _client.downloadPreview(image);

  @override
  Future<Uint8List> open(WaitImage image) async {
    if (image.fileType == 'image' || image.previewPath == null) {
      final file = await _client.downloadFile(image);
      if (isJpegOrPng(file)) return file;
    }
    return _client.downloadPreview(image);
  }

  @override
  void remove(
    WaitEntry entry, {
    void Function(BridgeException error)? onError,
  }) => _client.waitList.remove(entry, onError: onError);

  @override
  Future<void> clear() async {
    _round++;
    _current = null;
    _bridges.value = null;
    // Both, also when one fails.
    await Future.wait([_client.clear(), _store.clearAccess()]);
  }

  void dispose() {
    _round++;
    _client.dispose();
    _bridges.dispose();
  }
}

/// Whether [bytes] start as a JPEG or a PNG file does.
bool isJpegOrPng(Uint8List bytes) {
  bool startsWith(List<int> signature) =>
      bytes.length > signature.length &&
      listEquals(bytes.sublist(0, signature.length), signature);
  return startsWith(const [0xFF, 0xD8, 0xFF]) ||
      startsWith(const [0x89, 0x50, 0x4E, 0x47]);
}
