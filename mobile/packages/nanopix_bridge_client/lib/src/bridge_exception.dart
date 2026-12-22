/// Why a request to the bridge failed. The app maps each code to a localized message.
enum BridgeErrorCode {
  /// The PC does not answer, or the connection broke.
  unreachable,

  /// The bridge refused the pairing code.
  wrongPairingCode,

  /// Too many wrong codes from this phone; the bridge accepts new ones after a minute.
  tooManyAttempts,

  /// The PC is set up with another clinic's number.
  wrongClinic,

  /// No session with the bridge: never paired, the session expired, or it was cleared.
  notPaired,

  /// The bridge no longer has the image.
  imageGone,

  /// Someone else changed the entry first; the list already shows the new state.
  entryChanged,

  /// The entry is no longer on the bridge's list.
  entryGone,

  /// Any other answer.
  badResponse,
}

/// The only exception this package throws. It carries a code and nothing else: no address,
/// pairing code, token, patient name or underlying error, because exceptions end up in logs and
/// crash reports.
class BridgeException implements Exception {
  const BridgeException(this.code);

  final BridgeErrorCode code;

  @override
  String toString() => 'BridgeException(${code.name})';
}
