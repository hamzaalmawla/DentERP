import 'dart:convert';
import 'dart:typed_data';

import 'package:spu_dental/core/vault/local_cipher.dart';
import 'package:spu_dental/core/vault/storage_state.dart';

/// A cipher as the browser's, without a browser: another key or another place does not open.
class FakeCipher implements LocalCipher {
  FakeCipher([this.key = 1]);

  final int key;

  @override
  Future<Uint8List> seal(Uint8List plain, String place) async =>
      Uint8List.fromList([...utf8.encode('$key|$place|'), ...plain.map((b) => b ^ 0x5a)]);

  @override
  Future<Uint8List> open(Uint8List sealed, String place) async {
    final head = utf8.encode('$key|$place|');
    if (sealed.length < head.length) throw const FormatException();
    for (var i = 0; i < head.length; i++) {
      if (sealed[i] != head[i]) throw const FormatException();
    }
    return Uint8List.fromList([for (final b in sealed.skip(head.length)) b ^ 0x5a]);
  }

  @override
  Future<String> sealText(String plain, String place) async =>
      base64Encode(await seal(utf8.encode(plain), place));

  @override
  Future<String> openText(String sealed, String place) async =>
      utf8.decode(await open(base64Decode(sealed), place));
}

class FakeStorageState implements StorageState {
  bool keyIsNew = true;
  bool firstLogin = true;
  bool broken = false;
  int asked = 0;

  @override
  Future<bool> isKeyNewToDatabase() async => broken ? throw StateError('no key') : keyIsNew;

  @override
  Future<void> databaseIsClean() async => keyIsNew = false;

  @override
  Future<bool> takeFirstLogin() async {
    final first = firstLogin;
    firstLogin = false;
    return first;
  }

  @override
  Future<void> askToKeep() async => asked++;
}
