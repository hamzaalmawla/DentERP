import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../../shared/models/enums.dart';

/// Where the phone's push token comes from (port).
abstract interface class PushTokenSource {
  /// The platform sent with the token.
  DevicePlatform get platform;

  /// The current token, or null when push is off or not available on this phone.
  Future<String?> token();

  /// New tokens, when the push service replaces the old one.
  Stream<String> get tokenRefreshes;
}

/// Push is off: no token, so nothing is registered. Used until the Firebase project files
/// are added to the app (mobile/README.md, "Packages").
class DisabledPushTokenSource implements PushTokenSource {
  const DisabledPushTokenSource();

  @override
  DevicePlatform get platform => DevicePlatform.android;

  @override
  Future<String?> token() async => null;

  @override
  Stream<String> get tokenRefreshes => const Stream<String>.empty();
}

/// The FCM token from firebase_messaging (adapter). Firebase must be initialized first;
/// when it is not, there is no token and push stays off.
class FirebasePushTokenSource implements PushTokenSource {
  const FirebasePushTokenSource();

  @override
  DevicePlatform get platform => defaultTargetPlatform == TargetPlatform.iOS
      ? DevicePlatform.ios
      : DevicePlatform.android;

  /// Registers with FCM and waits for the token. Each registration also reaches
  /// [tokenRefreshes]; the same token is not sent twice (see DeviceRegistration).
  @override
  Future<String?> token() async {
    try {
      final messaging = FirebaseMessaging.instance;
      final registered = messaging.onRegistered.first;
      await messaging.register();
      return await registered.timeout(const Duration(seconds: 30));
    } on Object {
      return null;
    }
  }

  @override
  Stream<String> get tokenRefreshes {
    try {
      return FirebaseMessaging.instance.onRegistered;
    } on Object {
      return const Stream<String>.empty();
    }
  }
}
