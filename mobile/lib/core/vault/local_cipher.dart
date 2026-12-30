import 'dart:typed_data';

/// Encrypts what a feature puts in the local database (ADR-7ZADWZVWJH4CF). On a phone the whole
/// database is encrypted already, so [PlainCipher] changes nothing there.
///
/// `place` says where a value belongs, with its user. A value moved to another place does not
/// open. Throws when it cannot encrypt: nothing is ever kept in plain form instead.
abstract class LocalCipher {
  Future<Uint8List> seal(Uint8List plain, String place);

  /// Throws when [sealed] is not what [seal] made for [place].
  Future<Uint8List> open(Uint8List sealed, String place);

  Future<String> sealText(String plain, String place);
  Future<String> openText(String sealed, String place);
}

class PlainCipher implements LocalCipher {
  const PlainCipher();

  @override
  Future<Uint8List> seal(Uint8List plain, String place) async => plain;

  @override
  Future<Uint8List> open(Uint8List sealed, String place) async => sealed;

  @override
  Future<String> sealText(String plain, String place) async => plain;

  @override
  Future<String> openText(String sealed, String place) async => sealed;
}
