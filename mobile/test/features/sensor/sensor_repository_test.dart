import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nanopix_bridge_client/nanopix_bridge_client.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/sensor/model/sensor_repository.dart';
import 'package:spu_dental/features/sensor/model/sensor_store.dart';

import '../../../packages/nanopix_bridge_client/test/fake_bridge.dart';
import '../../core/api/fake_adapter.dart';
import '../../core/api/test_tokens.dart';
import 'sensor_fixtures.dart';

const _fast = BridgeTimings(
  connect: Duration(seconds: 2),
  answer: Duration(seconds: 2),
  reconnectAfter: _soon,
);
Duration _soon(int _) => const Duration(milliseconds: 20);

/// The real client and store against a bridge on this computer.
void main() {
  // No TestWidgetsFlutterBinding: it would block the sockets.
  const storage = FlutterSecureStorage();
  final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2]);
  late FakeBridge bridge;
  late FakeDiscovery discovery;
  late FakeAdapter server;
  late AuthSessionEvents events;
  late DateTime now;
  late int? user;

  FakeResponse allows(List<Map<String, Object?>> rows) =>
      FakeResponse(200, rows);

  BridgeSensorRepository make() {
    final store = SecureSensorStore();
    final repository = BridgeSensorRepository(
      api: ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: InMemoryTokenStore(tokensOf(7)),
          sessionEvents: events,
          activeRole: () => null,
          language: () => 'ar',
          adapter: server,
        ),
      ),
      store: store,
      userId: () async => user,
      client: BridgeClient(
        store: store,
        discovery: discovery.client(timeout: const Duration(milliseconds: 500)),
        timings: _fast,
      ),
      clock: () => now,
    );
    addTearDown(repository.dispose);
    return repository;
  }

  Future<BridgeSensorRepository> connected() async {
    final repository = make();
    await repository.check();
    await repository.connect(bridgeA);
    await until(() => repository.waitList.entries.isNotEmpty);
    return repository;
  }

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    bridge = await FakeBridge.start()
      ..rows = [
        row('a', images: {'e1': '08:00'}),
      ]
      ..files = {'/api/files/e1': jpeg, '/api/previews/e1': jpeg};
    discovery = await FakeDiscovery.start([bridge.discovered]);
    server = FakeAdapter((_) async => allows([bridgeJson()]));
    events = AuthSessionEvents();
    now = DateTime.utc(2026, 12, 14, 8);
    user = 7;
    addTearDown(() async {
      discovery.close();
      await bridge.close();
      await events.close();
    });
  });

  test(
    'test_us27_finds_the_bridge_by_number_and_pairs_with_the_code',
    () async {
      final repository = await connected();

      expect(server.requests.single.path, endsWith('sensor-bridges/'));
      expect(bridge.handshakes.single['pairing_token'], pairingCode);
      expect(repository.waitList.entries.single.id, 'a');
      expect(repository.connection.value, BridgeConnectionState.connected);
    },
  );

  test('test_us27_the_code_is_never_logged', () async {
    final printed = <String>[];
    final before = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add('$message');
    addTearDown(() => debugPrint = before);
    await runZoned(
      () async {
        final repository = await connected();
        server.handler = (_) async => allows([]);
        await repository.check();
      },
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => printed.add(line),
      ),
    );

    expect(printed.join(), isNot(contains(pairingCode)));
    expect(printed.join(), isNot(contains(bridge.token)));
  });

  test(
    'test_br16_a_freed_chair_clears_the_list_the_session_and_the_code',
    () async {
      final repository = await connected();
      await repository.preview(
        repository.waitList.entries.single.images.single,
      );
      expect(await storage.readAll(), isNotEmpty);

      server.handler = (_) async => allows([]);
      await repository.check();

      expect(repository.bridges.value, isEmpty);
      expect(repository.waitList.entries, isEmpty);
      expect(repository.connection.value, BridgeConnectionState.unpaired);
      expect(await storage.readAll(), isEmpty);
      expect(await repository.hasAccess(), isFalse);
      await expectLater(
        repository.connect(bridgeA),
        throwsA(
          isA<BridgeException>().having(
            (e) => e.code,
            'code',
            BridgeErrorCode.notPaired,
          ),
        ),
      );
    },
  );

  test(
    'a seat in another clinic ends the connection to the first one',
    () async {
      final repository = await connected();

      server.handler = (_) async =>
          allows([bridgeJson(clinicId: 6, sensorNumber: '8')]);
      await repository.check();

      expect(repository.waitList.entries, isEmpty);
      expect(await SecureSensorStore().readCredentials(), isNull);
      expect(repository.bridges.value!.single.sensorNumber, '8');
    },
  );

  test('a refusal by the server ends the access', () async {
    final repository = await connected();

    server.handler = (_) async =>
        FakeResponse(403, errorBody('permission_denied'));

    await expectLater(repository.check(), throwsA(isA<ApiError>()));
    expect(repository.waitList.entries, isEmpty);
    expect(await storage.readAll(), isEmpty);
  });

  group('while the server cannot be reached', () {
    Future<void> goOffline() async =>
        server.handler = (_) async => const FakeResponse(503);

    test(
      'the last answer still counts for a while, after a restart too',
      () async {
        await connected();
        await goOffline();
        now = now.add(BridgeSensorRepository.offlineLimit);

        final restarted = make();
        expect(await restarted.hasAccess(), isTrue);
        await restarted.check();

        expect(restarted.bridges.value, [bridgeA]);
      },
    );

    test('it does not count for longer', () async {
      final repository = await connected();
      await goOffline();
      now = now.add(
        BridgeSensorRepository.offlineLimit + const Duration(minutes: 1),
      );

      await expectLater(repository.check(), throwsA(isA<ApiError>()));
      expect(repository.waitList.entries, isEmpty);
      expect(await storage.readAll(), isEmpty);
    });

    test('it does not count when the clock was set back', () async {
      final repository = await connected();
      await goOffline();
      now = now.subtract(const Duration(minutes: 1));

      await expectLater(repository.check(), throwsA(isA<ApiError>()));
    });

    test('it does not count for another user of the phone', () async {
      await connected();
      await goOffline();
      user = 8;

      final restarted = make();
      await expectLater(restarted.check(), throwsA(isA<ApiError>()));
      expect(await storage.readAll(), isEmpty);
    });
  });

  test('with nobody logged in nothing is asked and nothing is kept', () async {
    final repository = await connected();
    final asked = server.requests.length;
    user = null;

    await repository.check();

    expect(server.requests, hasLength(asked));
    expect(await storage.readAll(), isEmpty);
  });

  test('an answer that arrives after a logout is not used', () async {
    final answer = Completer<FakeResponse>();
    server.handler = (_) => answer.future;
    final repository = make();
    final checking = repository.check();
    await pumpEventQueue();

    await repository.clear();
    answer.complete(allows([bridgeJson()]));
    await checking;

    expect(repository.bridges.value, isNull);
    expect(await storage.readAll(), isEmpty);
  });

  test(
    'a screen closed while the PC is looked for leaves no connection',
    () async {
      final repository = make();
      await repository.check();
      final connecting = repository.connect(bridgeA);
      repository.disconnect();

      await expectLater(connecting, throwsA(isA<BridgeException>()));
      expect(bridge.handshakes, isEmpty);
    },
  );

  test('a PC that does not answer is unreachable', () async {
    discovery.bridges.clear();
    final repository = make();
    await repository.check();

    await expectLater(
      repository.connect(bridgeA),
      throwsA(
        isA<BridgeException>().having(
          (e) => e.code,
          'code',
          BridgeErrorCode.unreachable,
        ),
      ),
    );
  });

  test(
    'an exported JPEG opens as it is; any other file as its preview',
    () async {
      final repository = await connected();
      final image = repository.waitList.entries.single.images.single;

      expect(await repository.open(image), jpeg);
      expect(bridge.downloads, ['/api/files/e1']);

      bridge.files['/api/files/e1'] = [0x49, 0x49, 0x2A, 0, 1]; // a TIFF
      expect(await repository.open(image), jpeg);
      expect(bridge.downloads.last, '/api/previews/e1');
    },
  );
}
