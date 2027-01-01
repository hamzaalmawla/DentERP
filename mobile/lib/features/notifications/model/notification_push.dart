import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../shared/text/file_numbers.dart';

/// One push message as the app uses it. The backend sends `notification_id`, `type` and
/// `target` (`case:123`) in the message data (SYS-03).
class PushMessage {
  const PushMessage({
    required this.notificationId,
    required this.title,
    required this.body,
    required this.target,
  });

  factory PushMessage.fromData({
    required String? title,
    required String? body,
    required Map<String, Object?> data,
  }) {
    final target = data['target']?.toString().trim();
    return PushMessage(
      notificationId: int.tryParse(data['notification_id']?.toString() ?? ''),
      title: title ?? '',
      body: body ?? '',
      target: target == null || target.isEmpty ? null : target,
    );
  }

  final int? notificationId;
  final String title;
  final String body;

  /// What tapping opens, `kind:id`; null when the message has none.
  final String? target;

  @override
  bool operator ==(Object other) =>
      other is PushMessage &&
      other.notificationId == notificationId &&
      other.title == title &&
      other.body == body &&
      other.target == target;

  @override
  int get hashCode => Object.hash(notificationId, title, body, target);
}

/// The push service (port).
abstract interface class PushMessages {
  /// Messages that arrive while the app is open (the phone shows nothing for them).
  Stream<PushMessage> get received;

  /// Messages the user tapped while the app was in the background.
  Stream<PushMessage> get opened;

  /// The message the user tapped to start the app, if any.
  Future<PushMessage?> initial();

  /// Asks the user to allow notifications (iOS, Android 13 and later).
  Future<void> requestPermission();
}

/// The notifications shown by the app itself, for pushes that arrive while it is open
/// (port).
abstract interface class LocalNotifier {
  Future<void> start();

  /// Shows [message] in the phone's notification tray; tapping it sends its target to
  /// [taps].
  Future<void> show(PushMessage message);

  /// The target (`kind:id`, or null) of each shown notification the user taps.
  Stream<String?> get taps;

  /// The target of the shown notification that started the app, if one did.
  Future<String?> launchPayload();
}

/// Push is off (no Firebase project files yet): no messages.
class DisabledPushMessages implements PushMessages {
  const DisabledPushMessages();

  @override
  Stream<PushMessage> get received => const Stream<PushMessage>.empty();

  @override
  Stream<PushMessage> get opened => const Stream<PushMessage>.empty();

  @override
  Future<PushMessage?> initial() async => null;

  @override
  Future<void> requestPermission() async {}
}

/// Push messages from firebase_messaging (adapter). Firebase must be started first; when it
/// is not, there are no messages.
class FirebasePushMessages implements PushMessages {
  const FirebasePushMessages();

  static PushMessage _from(RemoteMessage message) => PushMessage.fromData(
    title: message.notification?.title,
    body: message.notification?.body,
    data: message.data,
  );

  @override
  Stream<PushMessage> get received {
    try {
      return FirebaseMessaging.onMessage.map(_from);
    } on Object {
      return const Stream<PushMessage>.empty();
    }
  }

  @override
  Stream<PushMessage> get opened {
    try {
      return FirebaseMessaging.onMessageOpenedApp.map(_from);
    } on Object {
      return const Stream<PushMessage>.empty();
    }
  }

  @override
  Future<PushMessage?> initial() async {
    try {
      final message = await FirebaseMessaging.instance.getInitialMessage();
      return message == null ? null : _from(message);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> requestPermission() async {
    try {
      await FirebaseMessaging.instance.requestPermission();
    } on Object {
      // Push is not available on this phone: the in-app list still has every event.
    }
  }
}

/// No tray notifications (push off).
class DisabledLocalNotifier implements LocalNotifier {
  const DisabledLocalNotifier();

  @override
  Future<void> start() async {}

  @override
  Future<void> show(PushMessage message) async {}

  @override
  Stream<String?> get taps => const Stream<String?>.empty();

  @override
  Future<String?> launchPayload() async => null;
}

/// Tray notifications from flutter_local_notifications (adapter). [channelName] and
/// [channelDescription] are what Android shows in the app's notification settings.
class FlutterLocalNotifier implements LocalNotifier {
  FlutterLocalNotifier({required this.channelName, required this.channelDescription});

  /// The Android channel every notification of the app uses.
  static const String channelId = 'spu_notifications';

  final String channelName;
  final String channelDescription;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  final StreamController<String?> _taps = StreamController<String?>.broadcast();
  bool _started = false;
  int _nextId = 0;

  @override
  Future<void> start() async {
    if (_started) return;
    _started = true;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@drawable/ic_notification'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) => _taps.add(_payload(response.payload)),
      );
    } on Object {
      // Not available on this platform: pushes still reach the in-app list.
    }
  }

  @override
  Future<void> show(PushMessage message) async {
    try {
      await _plugin.show(
        id: message.notificationId ?? --_nextId,
        title: message.title,
        body: isolateFileNumbers(message.body),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: channelDescription,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: message.target ?? '',
      );
    } on Object {
      // Not shown; the notification is still in the in-app list.
    }
  }

  @override
  Stream<String?> get taps => _taps.stream;

  @override
  Future<String?> launchPayload() async {
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details == null || !details.didNotificationLaunchApp) return null;
      return _payload(details.notificationResponse?.payload);
    } on Object {
      return null;
    }
  }

  static String? _payload(String? value) => value == null || value.isEmpty ? null : value;
}

/// Connects the push service to the app: a push that arrives while the app is open is shown
/// in the tray and refreshes the list and badge; tapping a push or a tray notification
/// opens its target.
class NotificationPushHandler {
  NotificationPushHandler({
    required this._messages,
    required this._local,
    required this._open,
    required this._refresh,
  });

  final PushMessages _messages;
  final LocalNotifier _local;
  final void Function(String? target) _open;
  final void Function() _refresh;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  bool _disposed = false;

  Future<void> start() async {
    _subscriptions
      ..add(
        _messages.received.listen((message) {
          _refresh();
          _local.show(message).ignore();
        }),
      )
      ..add(_messages.opened.listen((message) => _open(message.target)))
      ..add(_local.taps.listen(_open));
    await _local.start();
    await _messages.requestPermission();
    final launch = await _messages.initial();
    if (_disposed) return;
    if (launch != null) {
      _open(launch.target);
      return;
    }
    final payload = await _local.launchPayload();
    if (!_disposed && payload != null) _open(payload);
  }

  Future<void> dispose() async {
    _disposed = true;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
  }
}
