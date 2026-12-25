import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nanopix_bridge_client/nanopix_bridge_client.dart';
import 'package:spu_dental/features/sensor/model/sensor_store.dart';

import 'sensor_fixtures.dart';

void main() {
  const storage = FlutterSecureStorage();
  const credentials = BridgeCredentials(
    host: '127.0.0.1',
    port: 1,
    clinicNumber: '7',
    token: 'test-session-token-1',
  );
  late SecureSensorStore store;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    store = SecureSensorStore();
  });

  test(
    'the pairing code and the session are in secure storage, and nowhere else',
    () async {
      final access = SensorAccess(
        userId: 7,
        confirmedAt: DateTime.utc(2026, 12, 14, 8),
        bridges: [bridgeA],
      );
      await store.writeAccess(access);
      await store.writeCredentials(credentials);

      final other = SecureSensorStore();
      final read = await other.readAccess();
      expect(read!.userId, 7);
      expect(read.confirmedAt, access.confirmedAt);
      expect(read.bridges, [bridgeA]);
      expect((await other.readCredentials())!.token, credentials.token);
      expect((await storage.readAll()).keys, {
        SecureSensorStore.accessKey,
        SecureSensorStore.sessionKey,
      });
    },
  );

  test("patients' names and previews are never written to the phone", () async {
    await store.writeList('[{"patient_name": "Patient A"}]');
    await store.writePreview('e1', Uint8List.fromList([1, 2]));

    expect(await store.readList(), contains('Patient A'));
    expect(await store.readPreview('e1'), [1, 2]);
    expect(await storage.readAll(), isEmpty);
    expect(await SecureSensorStore().readList(), isNull);
  });

  test('previews of images off the list are dropped', () async {
    await store.writePreview('e1', Uint8List(1));
    await store.writePreview('e2', Uint8List(1));

    await store.keepOnlyPreviews({'e2'});

    expect(await store.readPreview('e1'), isNull);
    expect(await store.readPreview('e2'), isNotNull);
  });

  test('clear drops the session, the list and the previews', () async {
    await store.writeCredentials(credentials);
    await store.writeList('[]');
    await store.writePreview('e1', Uint8List(1));

    await store.clear();

    expect(await store.readCredentials(), isNull);
    expect(await store.readList(), isNull);
    expect(await store.readPreview('e1'), isNull);
  });

  test('a damaged record counts as none', () async {
    for (final text in ['', '{', '[]', '{"user_id": 7}']) {
      expect(SensorAccess.tryDecode(text), isNull, reason: text);
    }
  });
}
