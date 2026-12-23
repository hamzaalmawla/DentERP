import 'package:flutter_test/flutter_test.dart';
import 'package:nanopix_bridge_client/nanopix_bridge_client.dart';

import 'fake_bridge.dart';

DiscoveredBridge bridge(String clinicNumber, int port) =>
    DiscoveredBridge(host: '127.0.0.1', port: port, clinicNumber: clinicNumber);

void main() {
  test(
    'picks the bridge by clinic number, at the address it answered from',
    () async {
      final network = await FakeDiscovery.start([
        bridge('17', 8017),
        bridge('8', 8008),
        bridge('7', 8007),
      ]);
      addTearDown(network.close);

      final found = await network.client().find('7');

      expect(found!.clinicNumber, '7');
      expect(found.port, 8007);
      expect(found.host, '127.0.0.1');
      expect(network.questions.first, 'NANOPIX_BRIDGE_DISCOVER');
    },
  );

  test(
    'finds none when only other clinics answer, and asks three times',
    () async {
      final network = await FakeDiscovery.start([bridge('8', 8008)]);
      addTearDown(network.close);

      final found = await network
          .client(timeout: const Duration(seconds: 1))
          .find('7');

      expect(found, isNull);
      expect(network.questions, hasLength(3));
    },
  );

  test('ignores an answer with an impossible port', () async {
    final network = await FakeDiscovery.start([bridge('7', 70000)]);
    addTearDown(network.close);

    expect(
      await network
          .client(timeout: const Duration(milliseconds: 200))
          .find('7'),
      isNull,
    );
  });
}
