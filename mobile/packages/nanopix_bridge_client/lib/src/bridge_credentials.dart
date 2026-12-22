import 'dart:convert';

import 'json.dart';

/// The session with one clinic's bridge. [token] is a secret: it belongs in secure storage.
class BridgeCredentials {
  const BridgeCredentials({
    required this.host,
    required this.port,
    required this.clinicNumber,
    required this.token,
  });

  final String host;
  final int port;

  /// The number the PC is set up with (`clinic_id`), equal to the clinic's `sensor_number`.
  final String clinicNumber;

  /// The session token the bridge gave for the pairing code.
  final String token;

  BridgeCredentials movedTo(String host, int port) => BridgeCredentials(
    host: host,
    port: port,
    clinicNumber: clinicNumber,
    token: token,
  );

  /// The text a store keeps, with the token in it.
  String encode() => jsonEncode({
    'host': host,
    'port': port,
    'clinic_number': clinicNumber,
    'token': token,
  });

  /// Reads [encode]'s text; null when it is missing or damaged.
  static BridgeCredentials? tryDecode(String? text) {
    final json = text == null ? null : decodeObject(text);
    if (json case {
      'host': final String host,
      'port': final int port,
      'clinic_number': final String clinicNumber,
      'token': final String token,
    }) {
      return BridgeCredentials(
        host: host,
        port: port,
        clinicNumber: clinicNumber,
        token: token,
      );
    }
    return null;
  }

  /// Without the token.
  @override
  String toString() => 'BridgeCredentials(clinic $clinicNumber)';
}
