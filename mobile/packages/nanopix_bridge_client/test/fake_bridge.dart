import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:nanopix_bridge_client/nanopix_bridge_client.dart';

const pairingCode = 'TEST-CODE-0001';

/// A bridge on this computer that speaks the protocol of Nanopix Bridge 1.2.
class FakeBridge {
  FakeBridge._(this._server, this.clinicNumber) {
    _server.listen(_onRequest);
  }

  static Future<FakeBridge> start({
    String clinicNumber = '7',
    int port = 0,
  }) async => FakeBridge._(
    await HttpServer.bind(InternetAddress.loopbackIPv4, port),
    clinicNumber,
  );

  final HttpServer _server;
  final List<WebSocket> _sockets = [];

  /// The number the PC is set up with now.
  String clinicNumber;
  String token = 'test-session-token-1';
  bool tooManyAttempts = false;

  /// Like a connection that died while the phone slept.
  bool silent = false;

  /// Overrides the answer to the handshake.
  String? handshakeBody;

  /// When set, HTTP answers wait for it.
  Completer<void>? hold;
  List<Map<String, Object?>> rows = [];
  Map<String, List<int>> files = {};

  final List<Map<String, Object?>> handshakes = [];
  final List<Map<String, Object?>> received = [];
  final List<String> downloads = [];
  int connections = 0;

  int get port => _server.port;

  DiscoveredBridge get discovered => DiscoveredBridge(
    host: '127.0.0.1',
    port: port,
    clinicNumber: clinicNumber,
  );

  void send(Map<String, Object?> message) {
    for (final socket in _sockets) {
      socket.add(jsonEncode(message));
    }
  }

  Future<void> dropConnections() async {
    final sockets = _sockets.toList();
    _sockets.clear();
    await Future.wait([for (final socket in sockets) socket.close()]);
  }

  Future<void> close() async {
    final release = hold;
    if (release != null && !release.isCompleted) release.complete();
    await dropConnections();
    await _server.close(force: true);
  }

  Future<void> _onRequest(HttpRequest request) async {
    if (request.uri.path == '/ws') return _onSocket(request);
    final body = await utf8.decodeStream(request);
    if (request.uri.path != '/api/handshake') {
      downloads.add(request.uri.path);
    } else {
      handshakes.add(jsonDecode(body) as Map<String, Object?>);
    }
    await hold?.future;
    final response = request.response;
    if (request.uri.path == '/api/handshake') {
      if (tooManyAttempts) {
        response.statusCode = 429;
      } else if (handshakes.last['pairing_token'] != pairingCode) {
        response.statusCode = 401;
      } else {
        response.write(
          handshakeBody ??
              jsonEncode({
                'session_token': token,
                'clinic': 'Test clinic',
                'clinic_id': clinicNumber,
                'ws_path': '/ws',
              }),
        );
      }
    } else if (request.headers.value('authorization') != 'Bearer $token') {
      response.statusCode = 401;
    } else if (files[request.uri.path] case final bytes?) {
      response.add(bytes);
    } else {
      response.statusCode = 404;
    }
    await response.close();
  }

  Future<void> _onSocket(HttpRequest request) async {
    final socket = await WebSocketTransformer.upgrade(request);
    socket.listen((raw) {
      final message = jsonDecode(raw as String) as Map<String, Object?>;
      received.add(message);
      switch (message['type']) {
        case 'auth' when message['token'] != token:
          socket.add(
            jsonEncode({
              'type': 'error',
              'code': 'unauthorized',
              'message': 'token expired',
            }),
          );
          unawaited(socket.close(4401));
        case 'auth':
          connections++;
          _sockets.add(socket);
          socket
            ..add(jsonEncode({'type': 'auth_ok', 'clinic_id': clinicNumber}))
            ..add(jsonEncode({'type': 'waitlist_snapshot', 'entries': rows}));
        case 'ping' when !silent:
          socket.add(jsonEncode({'type': 'pong'}));
      }
    });
  }
}

/// Answers discovery questions for [bridges] on this computer.
class FakeDiscovery {
  FakeDiscovery._(this._socket, this.bridges) {
    _socket.listen((_) async {
      final question = _socket.receive();
      if (question == null) return;
      questions.add(utf8.decode(question.data));
      for (final text in [
        'not json',
        jsonEncode({'service': 'something-else', 'clinic_id': '7', 'port': 1}),
        for (final bridge in bridges)
          jsonEncode({
            'service': 'nanopix-bridge',
            'name': 'Test clinic ${bridge.clinicNumber}',
            'clinic_id': bridge.clinicNumber,
            'host':
                '192.0.2.1', // a documentation address: the reply's own is used
            'port': bridge.port,
          }),
      ]) {
        // Zero means not sent: on Windows the message before is still on its way.
        while (!_closed &&
            _socket.send(utf8.encode(text), question.address, question.port) ==
                0) {
          await Future<void>.delayed(const Duration(milliseconds: 1));
        }
      }
    });
  }

  static Future<FakeDiscovery> start(List<DiscoveredBridge> bridges) async =>
      FakeDiscovery._(
        await RawDatagramSocket.bind(InternetAddress.loopbackIPv4, 0),
        bridges,
      );

  final RawDatagramSocket _socket;
  final List<DiscoveredBridge> bridges;
  final List<String> questions = [];

  BridgeDiscovery client({Duration timeout = const Duration(seconds: 3)}) =>
      BridgeDiscovery(
        address: '127.0.0.1',
        port: _socket.port,
        timeout: timeout,
      );

  bool _closed = false;

  void close() {
    _closed = true;
    _socket.close();
  }
}

/// A row of the bridge's list with one image per entry of [images] (id to time).
Map<String, Object?> row(
  String id, {
  String name = 'Patient A',
  String clinicNumber = '7',
  String status = 'waiting',
  int rev = 1,
  Map<String, String> images = const {},
}) => {
  'id': id,
  'clinic_id': clinicNumber,
  'clinic': 'Test clinic $clinicNumber',
  'patient_name': name,
  'status': status,
  'position': 1.0,
  'rev': rev,
  'images': [
    for (final MapEntry(key: exportId, value: time) in images.entries)
      {
        'export_id': exportId,
        'file_name': '$name.jpg',
        'file_type': 'image',
        'preview_path': '/api/previews/$exportId',
        'download_path': '/api/files/$exportId',
        'added_at': '2026-12-22T$time:00+00:00',
      },
  ],
};

/// Waits until [condition] holds, for at most five seconds.
Future<void> until(bool Function() condition) async {
  final limit = Stopwatch()..start();
  while (!condition()) {
    if (limit.elapsed > const Duration(seconds: 5)) {
      throw TimeoutException('the condition did not become true');
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}
