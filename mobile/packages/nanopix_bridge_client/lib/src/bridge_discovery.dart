import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'json.dart';

/// A bridge that answered on the Wi-Fi.
class DiscoveredBridge {
  const DiscoveredBridge({
    required this.host,
    required this.port,
    required this.clinicNumber,
  });

  final String host;
  final int port;

  /// The number the PC is set up with (`clinic_id`).
  final String clinicNumber;
}

/// Finds a clinic's bridge with a UDP broadcast on the Wi-Fi the phone is on.
///
/// iOS allows broadcasts only with Apple's multicast entitlement (see the ADR).
class BridgeDiscovery {
  const BridgeDiscovery({
    this.address = '255.255.255.255',
    this.port = 50505,
    this.timeout = const Duration(seconds: 3),
  });

  static const _question = 'NANOPIX_BRIDGE_DISCOVER';

  final String address;
  final int port;
  final Duration timeout;

  /// The bridge set up with [clinicNumber], or null when none answers in time. Bridges of other
  /// clinics are ignored.
  Future<DiscoveredBridge?> find(String clinicNumber) async {
    final RawDatagramSocket socket;
    try {
      socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    } on SocketException {
      return null; // no network
    }
    final answer = Completer<DiscoveredBridge?>();
    void finish(DiscoveredBridge? bridge) {
      if (!answer.isCompleted) answer.complete(bridge);
    }

    void ask() {
      try {
        socket.send(utf8.encode(_question), InternetAddress(address), port);
      } on SocketException {
        // No network now; the next question or the timeout decides.
      }
    }

    final subscription = socket.listen(
      (event) {
        final datagram = event == RawSocketEvent.read ? socket.receive() : null;
        final bridge = datagram == null ? null : _read(datagram);
        if (bridge?.clinicNumber == clinicNumber.trim()) finish(bridge);
      },
      onError: (Object _) {}, // e.g. "port unreachable" from one PC
    );
    // Three times: UDP gets lost on a busy Wi-Fi.
    final again = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      ask();
      if (timer.tick == 2) timer.cancel();
    });
    final limit = Timer(timeout, () => finish(null));
    try {
      socket.broadcastEnabled = true;
      ask();
      return await answer.future;
    } on SocketException {
      return null;
    } finally {
      again.cancel();
      limit.cancel();
      await subscription.cancel();
      socket.close();
    }
  }

  static DiscoveredBridge? _read(Datagram datagram) {
    final json = decodeObject(utf8.decode(datagram.data, allowMalformed: true));
    if (json
        case {
          'service': 'nanopix-bridge',
          'clinic_id': final String clinicNumber,
          'port': final int port,
        }
        when port > 0 && port < 65536) {
      return DiscoveredBridge(
        // The address the answer came from: the PC may have several network cards.
        host: datagram.address.address,
        port: port,
        clinicNumber: clinicNumber.trim(),
      );
    }
    return null;
  }
}
