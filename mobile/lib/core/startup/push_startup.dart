import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Whether this build has push on (`--dart-define=PUSH_ENABLED=true`). Such builds need the
/// Firebase project file (mobile/README.md, "Push notifications").
const bool pushEnabled = bool.fromEnvironment('PUSH_ENABLED');

/// Starts Firebase for push when [enabled] (ADR-39VTCYPDJDZPM). Returns whether it started.
///
/// A failure (no `google-services.json`, a bad file, no Google Play services) is logged and
/// never stops the app: it starts with push off, and FirebasePushTokenSource finds no token.
Future<bool> startPush({
  required bool enabled,
  Future<void> Function()? initialize,
  void Function(String message)? log,
}) async {
  if (!enabled) return false;
  try {
    await (initialize ?? _initializeFirebase)();
    return true;
  } on Object catch (error) {
    (log ?? debugPrint)('Push is off: Firebase did not start ($error).');
    return false;
  }
}

Future<void> _initializeFirebase() async {
  await Firebase.initializeApp();
}
