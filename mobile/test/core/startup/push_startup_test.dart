import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/startup/push_startup.dart';

void main() {
  group('startPush', () {
    test('push off: Firebase is never initialized', () async {
      var calls = 0;
      final started = await startPush(
        enabled: false,
        initialize: () async => calls++,
      );
      expect(started, isFalse);
      expect(calls, 0);
    });

    test('push on: Firebase is initialized once', () async {
      var calls = 0;
      final started = await startPush(
        enabled: true,
        initialize: () async => calls++,
      );
      expect(started, isTrue);
      expect(calls, 1);
    });

    final failures = <String, Object>{
      'FirebaseException': FirebaseException(
        plugin: 'core',
        message: 'no google-services.json',
      ),
      'PlatformException': PlatformException(code: 'channel-error'),
      'StateError': StateError('boom'),
    };
    for (final entry in failures.entries) {
      test('push on: a ${entry.key} is caught and push stays off', () async {
        final logs = <String>[];
        final started = await startPush(
          enabled: true,
          initialize: () async => throw entry.value,
          log: logs.add,
        );
        expect(started, isFalse);
        expect(logs, hasLength(1));
      });
    }

    test('push on: a synchronous throw is caught too', () async {
      final started = await startPush(
        enabled: true,
        initialize: () => throw StateError('sync'),
        log: (_) {},
      );
      expect(started, isFalse);
    });
  });
}
