import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'bridge_credentials.dart';
import 'bridge_discovery.dart';
import 'bridge_exception.dart';
import 'bridge_store.dart';
import 'json.dart';
import 'wait_list.dart';

enum BridgeConnectionState {
  /// No session with a bridge: call [BridgeClient.pair]. Also after the session expired.
  unpaired,
  connecting,
  connected,

  /// The connection dropped; the client keeps trying by itself.
  reconnecting,

  /// [BridgeClient.stop] was called; the session and the list are kept.
  stopped,
}

/// How long the client waits. Tests make these short.
class BridgeTimings {
  const BridgeTimings({
    this.connect = const Duration(seconds: 8),
    this.answer = const Duration(seconds: 30),
    this.pingEvery = const Duration(seconds: 20),
    this.deadAfter = const Duration(seconds: 45),
    this.reconnectAfter = backoff,
  });

  /// To open a connection.
  final Duration connect;

  /// For an answer to an HTTP request.
  final Duration answer;
  final Duration pingEvery;

  /// Without any message for this long the connection is dead, as after the phone slept.
  final Duration deadAfter;

  /// The wait before the n-th new try.
  final Duration Function(int attempt) reconnectAfter;

  /// 1 to 2 s, doubling up to 15 to 30 s; random, so the phones do not all return at once.
  static Duration backoff(int attempt) {
    final seconds = min(30, 1 << min(attempt, 5));
    return Duration(
      milliseconds: seconds * 500 + Random().nextInt(seconds * 500 + 1),
    );
  }
}

/// The phone's connection to one clinic's bridge.
///
/// It pairs once with the pairing code and then uses the session token the bridge gave. It
/// reconnects by itself, and looks for the PC again when its address may have changed.
///
/// It logs nothing, and throws only [BridgeException] (and the store's own error from [clear]).
class BridgeClient {
  BridgeClient({
    required this._store,
    this._deviceName = 'DentERP',
    this._platform = '',
    this._discovery = const BridgeDiscovery(),
    this._timings = const BridgeTimings(),
  });

  final BridgeStore _store;

  /// Shown on the clinic's PC; do not put the user's name in it.
  final String _deviceName;
  final String _platform;
  final BridgeDiscovery _discovery;
  final BridgeTimings _timings;

  // Its own Dio: the app's one adds the DentERP token to every request.
  late final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: _timings.connect,
      sendTimeout: _timings.answer,
      receiveTimeout: _timings.answer,
      responseType: ResponseType.bytes,
      followRedirects: false, // the token goes to the bridge only
      validateStatus: (_) => true,
    ),
  );

  final ValueNotifier<BridgeConnectionState> _state = ValueNotifier(
    BridgeConnectionState.unpaired,
  );
  ValueListenable<BridgeConnectionState> get state => _state;

  late final WaitList waitList = WaitList(
    send: _sendIfConnected,
    save: _saveList,
  );

  BridgeCredentials? _credentials;

  /// Changes whenever the session does, so work begun before [clear] cannot save after it.
  int _session = 0;

  /// Changes whenever the socket does, so a late answer to an old attempt is ignored.
  int _connection = 0;

  WebSocketChannel? _channel;
  StreamSubscription<Object?>? _subscription;
  Timer? _heartbeat;
  Timer? _retry;

  // The clock and not a Stopwatch, which may stand still while the phone sleeps.
  DateTime _lastHeard = DateTime.now();
  int _attempt = 0;
  bool _stopped = false;
  bool _disposed = false;

  /// The images on the list as last saved; null until this session saved one.
  Set<String>? _savedImages;
  Future<void> _writes = Future.value();

  /// Connects with the session kept for [clinicNumber]; false when the phone must [pair] first.
  /// A session kept for another clinic is cleared.
  Future<bool> start(String clinicNumber) async {
    clinicNumber = clinicNumber.trim();
    if (_credentials == null) await _load(clinicNumber);
    if (_disposed) return false;
    if (_credentials?.clinicNumber != clinicNumber) {
      await clear();
      return false;
    }
    _stopped = false;
    reconnectNow();
    return true;
  }

  /// The bridge of [clinicNumber] on this Wi-Fi, or null.
  Future<DiscoveredBridge?> find(String clinicNumber) =>
      _discovery.find(clinicNumber);

  /// Exchanges the [pairingCode] for a session with [bridge] and connects. What was kept from an
  /// earlier session is cleared. The code is not kept.
  Future<void> pair(
    DiscoveredBridge bridge, {
    required String pairingCode,
  }) async {
    final session = _session;
    _stopped = false;
    final (:status, :body) = await _request(
      'POST',
      host: bridge.host,
      port: bridge.port,
      path: '/api/handshake',
      data: {
        'pairing_token': pairingCode.trim(),
        'device_id': _randomId(),
        'device_name': _deviceName,
        'platform': _platform,
      },
    );
    if (status != 200) {
      throw BridgeException(switch (status) {
        401 => BridgeErrorCode.wrongPairingCode,
        429 => BridgeErrorCode.tooManyAttempts,
        _ => BridgeErrorCode.badResponse,
      });
    }
    final json = decodeObject(utf8.decode(body, allowMalformed: true));
    final token = asString(json?['session_token']);
    if (token == null) throw const BridgeException(BridgeErrorCode.badResponse);
    if (asString(json?['clinic_id'])?.trim() != bridge.clinicNumber) {
      throw const BridgeException(BridgeErrorCode.wrongClinic);
    }
    // Cleared, or paired by another call, while the bridge was answering.
    if (session != _session) {
      throw const BridgeException(BridgeErrorCode.notPaired);
    }
    clear()
        .ignore(); // what it could not delete, the new session's list replaces
    final credentials = _credentials = BridgeCredentials(
      host: bridge.host,
      port: bridge.port,
      clinicNumber: bridge.clinicNumber,
      token: token,
    );
    waitList.open(credentials.clinicNumber);
    _save(() => _store.writeCredentials(credentials));
    if (_stopped) {
      _state.value = BridgeConnectionState.stopped;
    } else {
      unawaited(_connect());
    }
  }

  /// Connects now instead of at the next try, e.g. when the app is opened again.
  void reconnectNow() {
    if (_stopped) return;
    // Every ping is answered, so after this long the connection did not survive the phone's sleep.
    final alive = _silence < _timings.pingEvery * 1.5;
    if (_channel != null && alive) return;
    _attempt = 0;
    unawaited(_connect());
  }

  /// Disconnects; the session and the list are kept for [start].
  void stop() {
    _stopped = true;
    _closeSocket();
    if (_credentials != null) _state.value = BridgeConnectionState.stopped;
  }

  /// Ends the session and deletes everything kept from it: the token, the list and the previews.
  /// Call it when the chair is freed (BR-16). In memory all is gone when this returns; the future
  /// completes when the store is empty too, or with the store's error.
  Future<void> clear() {
    _session++;
    _closeSocket();
    _credentials = null;
    _attempt = 0;
    _savedImages = null;
    waitList.clear();
    _state.value = BridgeConnectionState.unpaired;
    return _enqueue(_store.clear);
  }

  /// The JPEG preview of [image], kept in the store for when the phone is offline.
  Future<Uint8List> downloadPreview(WaitImage image) async {
    if (_credentials == null) {
      throw const BridgeException(BridgeErrorCode.notPaired);
    }
    final session = _session;
    final kept = await _readPreview(image.exportId);
    if (session != _session) {
      throw const BridgeException(BridgeErrorCode.notPaired);
    }
    if (kept != null) return kept;
    final path = image.previewPath;
    if (path == null) throw const BridgeException(BridgeErrorCode.imageGone);
    final bytes = await _download(path);
    if (waitList.contains(image)) {
      _save(() => _store.writePreview(image.exportId, bytes));
    }
    return bytes;
  }

  /// The original file of [image]. It is not kept.
  Future<Uint8List> downloadFile(WaitImage image) =>
      _download(image.downloadPath);

  /// Closes the connection. The store keeps the session: call [clear] first to end it.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _stopped = true;
    _session++;
    _closeSocket();
    _dio.close(force: true);
    waitList.dispose();
    _state.dispose();
  }

  // -- HTTP ---------------------------------------------------------------------

  Future<Uint8List> _download(String path) async {
    final session = _session;
    final credentials = _credentials;
    if (credentials == null) {
      throw const BridgeException(BridgeErrorCode.notPaired);
    }
    final (:status, :body) = await _request(
      'GET',
      host: credentials.host,
      port: credentials.port,
      path: path,
      token: credentials.token,
    );
    // The chair was freed meanwhile: the image must not be shown any more.
    if (session != _session) {
      throw const BridgeException(BridgeErrorCode.notPaired);
    }
    switch (status) {
      case 200:
        return body;
      case 401:
        _sessionRefused();
        throw const BridgeException(BridgeErrorCode.notPaired);
      case 404 || 410:
        throw const BridgeException(BridgeErrorCode.imageGone);
      default:
        throw const BridgeException(BridgeErrorCode.badResponse);
    }
  }

  Future<({int status, Uint8List body})> _request(
    String method, {
    required String host,
    required int port,
    required String path,
    Map<String, Object?>? data,
    String? token,
  }) async {
    try {
      final response = await _dio.requestUri<List<int>>(
        Uri(scheme: 'http', host: host, port: port, path: path),
        data: data,
        options: Options(
          method: method,
          headers: {if (token != null) 'Authorization': 'Bearer $token'},
        ),
      );
      return (
        status: response.statusCode ?? 0,
        body: Uint8List.fromList(response.data ?? const []),
      );
    } on Object {
      // Dio's exception holds the request, with the token or the pairing code in it.
      throw const BridgeException(BridgeErrorCode.unreachable);
    }
  }

  // -- WebSocket ----------------------------------------------------------------

  Future<void> _connect() async {
    final credentials = _credentials;
    _closeSocket();
    if (credentials == null || _stopped) return;
    final connection = _connection;
    _state.value = _attempt == 0
        ? BridgeConnectionState.connecting
        : BridgeConnectionState.reconnecting;
    final channel = WebSocketChannel.connect(
      Uri(
        scheme: 'ws',
        host: credentials.host,
        port: credentials.port,
        path: '/ws',
      ),
    );
    try {
      await channel.ready.timeout(_timings.connect);
    } on Object {
      _hangUp(channel);
      if (connection == _connection) _connectionLost();
      return;
    }
    if (connection != _connection) return _hangUp(channel);
    _channel = channel;
    _lastHeard = DateTime.now();
    _subscription = channel.stream.listen(
      _onMessage,
      onError: (Object _) => _connectionLost(),
      onDone: _connectionLost,
      cancelOnError: true,
    );
    // The token goes in the first message, not in the address. `since: -1` skips the history of
    // exports: the list holds all the app needs.
    _send({'type': 'auth', 'token': credentials.token, 'since': -1});
    _heartbeat = Timer.periodic(_timings.pingEvery, (_) {
      if (_silence > _timings.deadAfter) return _connectionLost();
      _send({'type': 'ping'});
    });
  }

  void _onMessage(Object? raw) {
    _lastHeard = DateTime.now();
    final message = raw is String ? decodeObject(raw) : null;
    if (message == null) return;
    switch (message['type']) {
      case 'auth_ok':
        if (!_isOurClinic(message)) return _sessionRefused();
        _attempt = 0;
        _state.value = BridgeConnectionState.connected;
      case 'settings_changed':
        if (!_isOurClinic(message)) _sessionRefused();
      case 'error' when message['code'] == 'unauthorized':
        _sessionRefused();
      default:
        waitList.handle(message);
    }
  }

  /// False when the PC was set up with another clinic's number since the phone paired.
  bool _isOurClinic(Map<String, Object?> message) =>
      asString(message['clinic_id'])?.trim() == _credentials?.clinicNumber;

  /// The bridge ended the session, e.g. the token expired: only a new pairing helps.
  void _sessionRefused() {
    // If the store fails here, the next start finds the refused token and ends up here again.
    clear().ignore();
  }

  void _connectionLost() {
    _closeSocket();
    if (_stopped || _credentials == null) return;
    _attempt++;
    _state.value = BridgeConnectionState.reconnecting;
    final connection = _connection;
    _retry = Timer(_timings.reconnectAfter(_attempt), () async {
      if (_attempt % 4 == 0) await _findAgain();
      if (connection == _connection) await _connect();
    });
  }

  /// The router may have given the PC a new address.
  Future<void> _findAgain() async {
    final session = _session;
    final credentials = _credentials;
    if (credentials == null) return;
    final bridge = await _discovery.find(credentials.clinicNumber);
    if (bridge == null || session != _session) return;
    if (bridge.host == credentials.host && bridge.port == credentials.port) {
      return;
    }
    final moved = _credentials = credentials.movedTo(bridge.host, bridge.port);
    _save(() => _store.writeCredentials(moved));
  }

  Duration get _silence => DateTime.now().difference(_lastHeard);

  bool _sendIfConnected(Map<String, Object?> message) {
    if (_state.value != BridgeConnectionState.connected) return false;
    _send(message);
    return true;
  }

  void _send(Map<String, Object?> message) =>
      _channel?.sink.add(jsonEncode(message));

  void _closeSocket() {
    _connection++;
    _retry?.cancel();
    _heartbeat?.cancel();
    _subscription?.cancel().ignore();
    _subscription = null;
    final channel = _channel;
    _channel = null;
    if (channel != null) {
      _hangUp(channel);
      waitList.connectionLost();
    }
  }

  /// Not awaited: a PC that is gone never answers the goodbye.
  static void _hangUp(WebSocketChannel channel) =>
      channel.sink.close().ignore();

  // -- store --------------------------------------------------------------------

  Future<void> _load(String clinicNumber) async {
    final session = _session;
    await _writes;
    BridgeCredentials? credentials;
    String? list;
    try {
      credentials = await _store.readCredentials();
      list = await _store.readList();
    } on Object {
      return; // unreadable: start() clears the store and the phone pairs again
    }
    if (session != _session || _credentials != null) return;
    if (credentials?.clinicNumber != clinicNumber) return;
    _credentials = credentials;
    waitList.open(clinicNumber, saved: list);
  }

  Future<Uint8List?> _readPreview(String exportId) async {
    try {
      return await _store.readPreview(exportId);
    } on Object {
      return null; // download it again
    }
  }

  void _saveList(String json, Set<String> exportIds) {
    _save(() => _store.writeList(json));
    if (_savedImages?.difference(exportIds).isNotEmpty ?? true) {
      _save(() => _store.keepOnlyPreviews(exportIds));
    }
    _savedImages = exportIds;
  }

  /// Saves for the current session. A failed write only costs the offline copy.
  void _save(Future<void> Function() write) => _enqueue(write).ignore();

  /// One write at a time, in order, so that what [clear] deletes stays deleted.
  Future<void> _enqueue(Future<void> Function() write) {
    final done = _writes.then((_) => write());
    _writes = done.then((_) {}, onError: (Object _) {});
    return done;
  }

  static String _randomId() {
    final random = Random.secure();
    return [
      for (var i = 0; i < 16; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }
}
