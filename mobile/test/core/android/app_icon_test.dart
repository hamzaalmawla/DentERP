import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The icon files Android looks up by name. A missing one fails only on a phone: the build
/// stops, or the notification is silently not shown.
void main() {
  const res = 'android/app/src/main/res';
  // The side of a 1 dp square in each folder.
  const scales = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};

  /// Width and height of a PNG, from its header.
  (int, int) pngSize(String path) {
    final bytes = File(path).readAsBytesSync().buffer.asByteData();
    return (bytes.getUint32(16), bytes.getUint32(20));
  }

  for (final MapEntry(key: density, value: scale) in scales.entries) {
    test('every icon has its size for $density', () {
      const icons = {
        'mipmap/ic_launcher': 48,
        'mipmap/ic_launcher_foreground': 108,
        'drawable/ic_notification': 24,
      };
      for (final MapEntry(key: icon, value: dp) in icons.entries) {
        final [folder, name] = icon.split('/');
        final side = (dp * scale).round();
        expect(pngSize('$res/$folder-$density/$name.png'), (side, side), reason: '$icon $density');
      }
    });
  }

  test('the shaped icon uses the drawing and a background that exists', () {
    final icon = File('$res/mipmap-anydpi-v26/ic_launcher.xml').readAsStringSync();
    expect(icon, contains('@mipmap/ic_launcher_foreground'));
    expect(icon, contains('@drawable/ic_launcher_background'));
    expect(File('$res/drawable/ic_launcher_background.xml').existsSync(), isTrue);
  });

  test('notifications use the plain tooth, in the app and while it is closed', () {
    expect(
      File('lib/features/notifications/model/notification_push.dart').readAsStringSync(),
      contains("AndroidInitializationSettings('@drawable/ic_notification')"),
    );
    expect(
      File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
      contains('android:resource="@drawable/ic_notification"'),
    );
  });
}
