// It reports on the console.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:spu_dental/core/vault/browser_vault.dart';

/// The real encryption and storage of a browser. Not run by `flutter test`: its Chrome runner
/// loads no test with this Flutter version. So this is a page of its own (mobile/README.md, "Web"):
/// it prints one line for each check, then `PASSED` or `FAILED`.
Future<void> main() async {
  final checks = <String, Future<void> Function()>{};
  void test(String name, Future<void> Function() body) => checks[name] = body;

  var count = 0;
  String newName() => 'vault_test_${DateTime.now().microsecondsSinceEpoch}_${count++}';

  test('opens what it sealed, also after a new start', () async {
    final name = newName();
    final sealed = await BrowserVault(name: name).sealText('مريض 12', 'a/1');

    expect(sealed.contains('12') || sealed.contains('مريض'), false);
    expect(utf8.decode(base64Decode(sealed), allowMalformed: true).contains('12'), false);
    expect(await BrowserVault(name: name).openText(sealed, 'a/1'), 'مريض 12');
  });

  test('the same value is never sealed the same way twice', () async {
    final vault = BrowserVault(name: newName());
    expect(await vault.sealText('x', 'a') != await vault.sealText('x', 'a'), true);
  });

  test('does not open at another place, with another key, or changed', () async {
    final vault = BrowserVault(name: newName());
    final sealed = await vault.seal(Uint8List.fromList([1, 2, 3]), 'a/1');

    await fails(vault.open(sealed, 'a/2'));
    await fails(BrowserVault(name: newName()).open(sealed, 'a/1'));
    await fails(vault.open(Uint8List(5), 'a/1'));
    sealed[sealed.length - 1] ^= 1;
    await fails(vault.open(sealed, 'a/1'));
  });

  test('two first starts at the same time get the same key', () async {
    final name = newName();
    final vaults = [BrowserVault(name: name), BrowserVault(name: name)];
    final sealed = await Future.wait([for (final v in vaults) v.sealText('x', 'a')]);

    expect(await vaults[0].openText(sealed[1], 'a'), 'x');
    expect(await vaults[1].openText(sealed[0], 'a'), 'x');
  });

  test('a large photo comes back as it was', () async {
    final vault = BrowserVault(name: newName());
    final photo = Uint8List.fromList(List.generate(2 * 1024 * 1024, (i) => i % 251));
    expect(base64Encode(await vault.open(await vault.seal(photo, 'p'), 'p')), base64Encode(photo));
  });

  test('the login is kept, sealed, and gone after the logout', () async {
    final name = newName();
    await BrowserSecrets(BrowserVault(name: name)).write('auth.refresh', 'token-1');

    final again = BrowserSecrets(BrowserVault(name: name));
    expect(await again.read('auth.refresh'), 'token-1');
    expect(await again.read('auth.access'), null);

    await again.delete('auth.refresh');
    expect(await BrowserSecrets(BrowserVault(name: name)).read('auth.refresh'), null);
  });

  test('the marks last as long as the key', () async {
    final name = newName();
    final state = BrowserStorageState(BrowserVault(name: name));
    expect(await state.isKeyNewToDatabase(), true);
    await state.databaseIsClean();
    expect(await state.takeFirstLogin(), true);

    final later = BrowserStorageState(BrowserVault(name: name));
    expect(await later.isKeyNewToDatabase(), false);
    expect(await later.takeFirstLogin(), false);
  });

  test('the login of the first web builds is deleted with the new key', () async {
    final storage = globalContext['localStorage']! as JSObject;
    storage.callMethod('setItem'.toJS, 'FlutterSecureStorage.auth.refresh'.toJS, 'x'.toJS);
    storage.callMethod('setItem'.toJS, 'other'.toJS, 'y'.toJS);

    await BrowserVault(name: newName()).seal(utf8.encode('x'), 'a');
    expect(
      storage.callMethod('getItem'.toJS, 'FlutterSecureStorage.auth.refresh'.toJS).isUndefinedOrNull,
      true,
    );
    expect(storage.callMethod('getItem'.toJS, 'other'.toJS).isUndefinedOrNull, false);
  });

  var failed = 0;
  for (final MapEntry(key: name, value: body) in checks.entries) {
    try {
      await body();
      print('ok $name');
    } on Object catch (error) {
      failed++;
      print('NOT OK $name: $error');
    }
  }
  print(failed == 0 ? 'PASSED ${checks.length}' : 'FAILED $failed');
}

void expect(Object? actual, Object? expected) {
  if (actual != expected) throw StateError('$actual is not $expected');
}

Future<void> fails(Future<Object?> run) async {
  try {
    await run;
  } on Object {
    return;
  }
  throw StateError('It did not fail.');
}
