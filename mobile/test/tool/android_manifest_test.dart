import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // FirebasePushTokenSource uses register()/onRegistered (Firebase Installation IDs).
  // Without this flag firebase_messaging fails with "API disabled" and push stays off.
  test('the Android manifest enables FCM installation IDs', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(
      RegExp(
        r'<meta-data\s+android:name="firebase_messaging_installation_id_enabled"\s+'
        r'android:value="true"\s*/>',
      ).hasMatch(manifest),
      isTrue,
    );
  });

  // Release builds have only the main manifest; without it the app reaches no server.
  test('release builds may use the network', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('<uses-permission android:name="android.permission.INTERNET"/>'));
  });
}
