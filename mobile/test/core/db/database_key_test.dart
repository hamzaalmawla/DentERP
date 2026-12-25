import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/db/database_key.dart';

/// What the key store sends to the plugin. In its own file: `setMockInitialValues` replaces the
/// channel for every test after it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late List<MethodCall> calls;
  late Map<String, String> kept;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    calls = [];
    kept = {};
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      final arguments = call.arguments as Map;
      final key = arguments['key'] as String;
      if (call.method == 'write') kept[key] = arguments['value'] as String;
      return call.method == 'read' ? kept[key] : null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  });

  Map<Object?, Object?> optionsOf(MethodCall call) =>
      (call.arguments as Map)['options'] as Map<Object?, Object?>;

  test('on Android the key has its own storage, which never resets itself', () async {
    await DatabaseKeyStore().create();

    expect(calls.map((call) => call.method), ['write', 'read']);
    for (final call in calls) {
      expect(optionsOf(call), containsPair('resetOnError', 'false'));
      expect(optionsOf(call), containsPair('migrateOnAlgorithmChange', 'false'));
      expect(optionsOf(call), containsPair('storageNamespace', 'spu_dental_db_key'));
    }
  });

  // Nothing migrates the key, so a package update that changes a default must stop here: with
  // another algorithm the phones in use could not read their key any more.
  test('the algorithms of the kept key do not change', () async {
    await DatabaseKeyStore().read();

    expect(
      optionsOf(calls.single),
      allOf(
        containsPair('keyCipherAlgorithm', 'RSA_ECB_OAEPwithSHA_256andMGF1Padding'),
        containsPair('storageCipherAlgorithm', 'AES_GCM_NoPadding'),
      ),
    );
  });

  test('the storages of the session and the sensor keep the default one', () async {
    await const FlutterSecureStorage().read(key: 'x');

    expect(optionsOf(calls.single), containsPair('storageNamespace', ''));
  });

  test('a read that fails is an error, not a missing key', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'Exception encountered'),
    );

    await expectLater(DatabaseKeyStore().read(), throwsA(isA<PlatformException>()));
  });
}
