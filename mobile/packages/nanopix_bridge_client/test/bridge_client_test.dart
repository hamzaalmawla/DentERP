import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nanopix_bridge_client/nanopix_bridge_client.dart';

import 'fake_bridge.dart';

const _fast = BridgeTimings(
  connect: Duration(seconds: 2),
  answer: Duration(seconds: 2),
  pingEvery: Duration(milliseconds: 50),
  deadAfter: Duration(seconds: 5),
  reconnectAfter: _shortWait,
);
Duration _shortWait(int _) => const Duration(milliseconds: 20);

Matcher throwsCode(BridgeErrorCode code) =>
    throwsA(isA<BridgeException>().having((e) => e.code, 'code', code));

void main() {
  late FakeBridge bridge;
  late InMemoryBridgeStore store;

  BridgeClient makeClient({
    BridgeStore? on,
    BridgeDiscovery discovery = const BridgeDiscovery(
      address: '127.0.0.1',
      timeout: Duration(milliseconds: 50),
    ),
    BridgeTimings timings = _fast,
  }) {
    final client = BridgeClient(
      store: on ?? store,
      discovery: discovery,
      timings: timings,
    );
    addTearDown(client.dispose);
    return client;
  }

  /// A client that is paired, connected and shows the bridge's rows.
  Future<BridgeClient> connectedClient({
    BridgeStore? on,
    BridgeDiscovery? discovery,
    BridgeTimings timings = _fast,
  }) async {
    final client = discovery == null
        ? makeClient(on: on, timings: timings)
        : makeClient(on: on, discovery: discovery, timings: timings);
    await client.pair(bridge.discovered, pairingCode: pairingCode);
    await until(
      () =>
          client.state.value == BridgeConnectionState.connected &&
          client.waitList.entries.length == bridge.rows.length,
    );
    return client;
  }

  setUp(() async {
    bridge = await FakeBridge.start();
    bridge
      ..rows = [
        row('a', images: {'a1': '08:00'}),
        row('b', name: 'Patient B', images: {'b1': '09:00'}),
      ]
      ..files = {
        '/api/previews/a1': [1, 2, 3],
        '/api/previews/b1': [4, 5, 6],
        '/api/files/a1': [7, 8, 9],
      };
    store = InMemoryBridgeStore();
  });
  tearDown(() => bridge.close());

  group('pairing', () {
    test('accepted: keeps the session, connects and shows the list', () async {
      final client = await connectedClient();

      expect([for (final e in client.waitList.entries) e.id], ['b', 'a']);
      expect(store.credentials!.token, bridge.token);
      expect(store.credentials!.clinicNumber, '7');
      expect(store.list, contains('b1'));
      expect(bridge.handshakes.single['pairing_token'], pairingCode);
      expect(bridge.received.first, {
        'type': 'auth',
        'token': bridge.token,
        'since': -1,
      });
    });

    test('refused: wrong code, too many attempts, damaged answer', () async {
      final client = makeClient();
      Future<void> pair(String code) =>
          client.pair(bridge.discovered, pairingCode: code);

      await expectLater(
        pair('WRONG'),
        throwsCode(BridgeErrorCode.wrongPairingCode),
      );
      bridge.handshakeBody = '{"session_token": "test-session-tok';
      await expectLater(
        pair(pairingCode),
        throwsCode(BridgeErrorCode.badResponse),
      );
      bridge.tooManyAttempts = true;
      await expectLater(
        pair(pairingCode),
        throwsCode(BridgeErrorCode.tooManyAttempts),
      );
      expect(client.state.value, BridgeConnectionState.unpaired);
      expect(store.isEmpty, isTrue);
    });

    test('refused: the PC belongs to another clinic (BR-16)', () async {
      final expected = bridge.discovered;
      bridge.clinicNumber = '8';
      await expectLater(
        makeClient().pair(expected, pairingCode: pairingCode),
        throwsCode(BridgeErrorCode.wrongClinic),
      );
      expect(store.isEmpty, isTrue);
    });

    test('refused: the PC does not answer', () async {
      final gone = bridge.discovered;
      await bridge.close();
      await expectLater(
        makeClient().pair(gone, pairingCode: pairingCode),
        throwsCode(BridgeErrorCode.unreachable),
      );
    });

    test('sends a new random device id each time', () async {
      final client = await connectedClient();
      await client.pair(bridge.discovered, pairingCode: pairingCode);
      final ids = {for (final h in bridge.handshakes) h['device_id']};
      expect(ids, hasLength(2));
    });
  });

  group('start', () {
    test('without a kept session asks for pairing', () async {
      expect(await makeClient().start('7'), isFalse);
    });

    test('shows the last list before connecting, then connects', () async {
      (await connectedClient()).dispose();
      final port = bridge.port;
      await bridge.close();

      final client = makeClient();
      expect(await client.start('7'), isTrue);
      expect([for (final e in client.waitList.entries) e.id], ['b', 'a']);
      await until(
        () => client.state.value == BridgeConnectionState.reconnecting,
      );

      final again = await FakeBridge.start(port: port);
      addTearDown(again.close);
      again.rows = [
        row('c', images: {'c1': '10:00'}),
      ];
      await until(() => client.waitList.entries.singleOrNull?.id == 'c');
      expect(client.state.value, BridgeConnectionState.connected);
      expect(again.handshakes, isEmpty);
    });

    test('clears a session kept for another clinic (BR-16)', () async {
      (await connectedClient()).dispose();
      final client = makeClient();
      expect(await client.start('8'), isFalse);
      expect(client.waitList.entries, isEmpty);
      expect(store.isEmpty, isTrue);
    });

    test('pairs again when the store cannot be read', () async {
      final broken = _BrokenReads();
      expect(await makeClient(on: broken).start('7'), isFalse);
    });

    test('resumes after stop, which keeps the list', () async {
      final client = await connectedClient();
      client.stop();
      expect(client.state.value, BridgeConnectionState.stopped);
      expect(client.waitList.entries, hasLength(2));
      expect(await client.start('7'), isTrue);
      await until(() => client.state.value == BridgeConnectionState.connected);
      expect(bridge.handshakes, hasLength(1));
    });
  });

  group('session ended by the bridge', () {
    Future<void> expectCleared(BridgeClient client) async {
      await until(() => client.state.value == BridgeConnectionState.unpaired);
      expect(client.waitList.entries, isEmpty);
      await until(() => store.isEmpty);
    }

    test('token expired, found when connecting', () async {
      final client = await connectedClient();
      final connections = bridge.connections;
      bridge.token = 'test-session-token-2';
      await bridge.dropConnections();
      await expectCleared(client);
      expect(bridge.connections, connections); // it does not keep trying

      await client.pair(bridge.discovered, pairingCode: pairingCode);
      await until(() => client.state.value == BridgeConnectionState.connected);
    });

    test('token expired, found when downloading', () async {
      final client = await connectedClient();
      final image = client.waitList.entries.last.images.single;
      bridge.token = 'test-session-token-2';
      await expectLater(
        client.downloadPreview(image),
        throwsCode(BridgeErrorCode.notPaired),
      );
      await expectCleared(client);
    });

    test('the PC was given to another clinic (BR-16)', () async {
      final client = await connectedClient();
      bridge.send({'type': 'settings_changed', 'clinic_id': '8'});
      await expectCleared(client);
    });
  });

  group('connection', () {
    test('comes back by itself after it drops, with the changes', () async {
      final client = await connectedClient();
      final states = <BridgeConnectionState>[];
      client.state.addListener(() => states.add(client.state.value));

      bridge.rows = [
        ...bridge.rows,
        row('c', images: {'c1': '10:00'}),
      ];
      await bridge.dropConnections();
      await until(() => client.waitList.entries.length == 3);

      expect(states, [
        BridgeConnectionState.reconnecting,
        BridgeConnectionState.connected,
      ]);
      expect(bridge.connections, 2);
      expect(bridge.handshakes, hasLength(1));
    });

    test('is dropped and opened again when the PC falls silent', () async {
      await connectedClient(
        timings: const BridgeTimings(
          pingEvery: Duration(milliseconds: 100),
          deadAfter: Duration.zero,
          reconnectAfter: _shortWait,
        ),
      );
      await until(() => bridge.connections > 1);
    });

    test('is opened again at once on resume after the phone slept', () async {
      final client = await connectedClient();
      await client.start('7');
      expect(bridge.connections, 1); // a live connection is kept

      bridge.silent = true;
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(bridge.connections, 1);
      await client.start('7');
      await until(() => bridge.connections == 2);
    });

    test('finds the PC again at a new address', () async {
      final network = await FakeDiscovery.start([]);
      addTearDown(network.close);
      final client = await connectedClient(
        discovery: network.client(),
        // Windows takes two seconds to refuse a connection.
        timings: const BridgeTimings(
          connect: Duration(milliseconds: 300),
          reconnectAfter: _shortWait,
        ),
      );

      final moved = await FakeBridge.start();
      addTearDown(moved.close);
      moved.rows = [
        row('c', images: {'c1': '10:00'}),
      ];
      await bridge.close();
      network.bridges.add(moved.discovered);

      await until(() => client.waitList.entries.singleOrNull?.id == 'c');
      await until(() => store.credentials!.port == moved.port);
      expect(moved.handshakes, isEmpty);
    });

    test('live changes and a removal pass through it', () async {
      final client = await connectedClient();
      client.waitList.remove(client.waitList.entries.first);
      await until(
        () => bridge.received.any((m) => m['type'] == 'waitlist_edit'),
      );
      bridge.send({
        'type': 'waitlist_update',
        'entry': row('b', status: 'removed', rev: 2),
      });
      await until(() => client.waitList.entries.length == 1);
    });
  });

  group('downloads', () {
    test('a preview is kept for offline use, an original is not', () async {
      final client = await connectedClient();
      final image = client.waitList.entries.last.images.single;
      expect(await client.downloadPreview(image), [1, 2, 3]);
      expect(await client.downloadFile(image), [7, 8, 9]);
      await bridge.close();

      expect(await client.downloadPreview(image), [1, 2, 3]);
      await expectLater(
        client.downloadFile(image),
        throwsCode(BridgeErrorCode.unreachable),
      );
      expect(store.previews.keys, ['a1']);
    });

    test('an image the PC no longer has', () async {
      final client = await connectedClient();
      await expectLater(
        client.downloadFile(client.waitList.entries.first.images.single),
        throwsCode(BridgeErrorCode.imageGone),
      );
    });

    test('previews of images that left the list are deleted', () async {
      final client = await connectedClient();
      for (final entry in client.waitList.entries) {
        await client.downloadPreview(entry.images.single);
      }
      await until(() => store.previews.length == 2);
      bridge.send({
        'type': 'waitlist_update',
        'entry': row('b', status: 'removed', rev: 2),
      });
      await until(() => store.previews.length == 1);
      expect(store.previews.keys, ['a1']);
    });

    test('previews left from an earlier run are deleted too', () async {
      (await connectedClient()).dispose();
      store.previews['old'] = Uint8List(1);
      await makeClient().start('7');
      await until(() => store.previews.isEmpty);
    });
  });

  group('clear, when the chair is freed (BR-16)', () {
    test('leaves nothing in memory, in the store or connected', () async {
      final client = await connectedClient();
      final image = client.waitList.entries.first.images.single;
      await client.downloadPreview(image);

      final cleared = client.clear();
      expect(client.waitList.entries, isEmpty); // at once
      expect(client.state.value, BridgeConnectionState.unpaired);
      await expectLater(
        client.downloadPreview(image),
        throwsCode(BridgeErrorCode.notPaired),
      );
      await cleared;
      expect(store.isEmpty, isTrue);

      // It neither reconnects nor takes in what the bridge still sends.
      bridge.send({
        'type': 'waitlist_update',
        'entry': row('c', images: {'c1': '10:00'}),
      });
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(bridge.connections, 1);
      expect(client.waitList.entries, isEmpty);
      expect(store.isEmpty, isTrue);
      expect(await client.start('7'), isFalse);
    });

    test('a download under way is neither shown nor saved', () async {
      final client = await connectedClient();
      bridge.hold = Completer();
      final download = expectLater(
        client.downloadPreview(client.waitList.entries.first.images.single),
        throwsCode(BridgeErrorCode.notPaired),
      );
      await until(() => bridge.downloads.isNotEmpty);
      await client.clear();
      bridge.hold!.complete();
      await download;
      expect(store.isEmpty, isTrue);
    });

    test('a pairing under way does not bring the list back', () async {
      final client = makeClient();
      bridge.hold = Completer();
      final pairing = expectLater(
        client.pair(bridge.discovered, pairingCode: pairingCode),
        throwsCode(BridgeErrorCode.notPaired),
      );
      await until(() => bridge.handshakes.isNotEmpty);
      await client.clear();
      bridge.hold!.complete();
      await pairing;
      expect(client.state.value, BridgeConnectionState.unpaired);
      expect(store.isEmpty, isTrue);
    });

    test('a connection under way is dropped', () async {
      final client = makeClient();
      await client.pair(bridge.discovered, pairingCode: pairingCode);
      expect(client.state.value, BridgeConnectionState.connecting);
      await client.clear();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(bridge.connections, 0);
      expect(client.state.value, BridgeConnectionState.unpaired);
      expect(store.isEmpty, isTrue);
    });

    test('waits for a slow write that began before it', () async {
      final slow = _SlowWrites();
      final client = await connectedClient(on: slow);
      final writesBefore = slow.writes;
      bridge.send({
        'type': 'waitlist_update',
        'entry': row('c', images: {'c1': '10:00'}),
      });
      await until(() => client.waitList.entries.length == 3);
      await client.clear();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(slow.writes, greaterThan(writesBefore));
      expect(slow.isEmpty, isTrue);
    });

    test('tells the caller when the store could not be cleared', () async {
      final client = await connectedClient(on: _BrokenClear());
      await expectLater(client.clear(), throwsA(isA<FileSystemException>()));
      expect(client.waitList.entries, isEmpty);
    });
  });

  test('secrets are in no log, exception or toString', () async {
    final output = <String>[];
    final originalDebugPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) => output.add('$message');
    addTearDown(() => debugPrint = originalDebugPrint);

    await runZoned(
      () async {
        Future<void> keepError(Future<Object?> Function() action) async {
          try {
            await action();
            fail('expected an exception');
          } on BridgeException catch (error, stack) {
            output.add('$error $stack');
          }
        }

        final client = await connectedClient();
        output
          ..add('$client ${client.waitList} ${store.credentials}')
          ..add('${client.waitList.entries.first}')
          ..add('${client.waitList.entries.first.images.first}');
        final image = client.waitList.entries.last.images.single;
        bridge.handshakeBody = '{"session_token": "${bridge.token}", oops';
        await keepError(
          () => client.pair(bridge.discovered, pairingCode: pairingCode),
        );
        final gone = bridge.discovered;
        await bridge.close();
        await keepError(() => client.downloadFile(image));
        await keepError(() => client.pair(gone, pairingCode: pairingCode));
        await until(
          () => client.state.value == BridgeConnectionState.reconnecting,
        );
        await Future<void>.delayed(const Duration(milliseconds: 100));
      },
      zoneSpecification: ZoneSpecification(
        print: (self, parent, zone, line) => output.add(line),
      ),
    );

    final text = output.join('\n');
    expect(text, contains('BridgeException(unreachable)'));
    expect(text, isNot(contains(pairingCode)));
    expect(text, isNot(contains(bridge.token)));
    expect(text, isNot(contains('Patient')));
  });

  test('credentials survive encoding; damaged ones are none', () {
    const credentials = BridgeCredentials(
      host: '192.0.2.7',
      port: 8080,
      clinicNumber: '7',
      token: 'test-session-token-1',
    );
    final read = BridgeCredentials.tryDecode(credentials.encode())!;
    expect(
      (read.host, read.port, read.clinicNumber, read.token),
      ('192.0.2.7', 8080, '7', 'test-session-token-1'),
    );
    expect(BridgeCredentials.tryDecode('{"token": "test'), isNull);
    expect(BridgeCredentials.tryDecode(null), isNull);
  });

  test('the wait between tries grows, up to 30 seconds', () {
    for (final (attempt, seconds) in [(1, 2), (2, 4), (3, 8), (9, 30)]) {
      final wait = BridgeTimings.backoff(attempt).inMilliseconds;
      expect(wait, inInclusiveRange(seconds * 500, seconds * 1000));
    }
  });
}

class _BrokenReads extends InMemoryBridgeStore {
  @override
  Future<BridgeCredentials?> readCredentials() =>
      throw const FileSystemException();
}

class _BrokenClear extends InMemoryBridgeStore {
  int _clears = 0;

  @override
  Future<void> clear() async {
    // The first one is part of pairing.
    if (_clears++ > 0) throw const FileSystemException();
    return super.clear();
  }
}

class _SlowWrites extends InMemoryBridgeStore {
  int writes = 0;

  @override
  Future<void> writeList(String json) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    writes++;
    return super.writeList(json);
  }
}
