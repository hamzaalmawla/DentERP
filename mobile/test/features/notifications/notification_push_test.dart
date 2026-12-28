import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/features/maintenance/maintenance_routes.dart';
import 'package:spu_dental/features/notifications/model/notification_push.dart';
import 'package:spu_dental/features/notifications/viewmodel/notifications_providers.dart';
import 'package:spu_dental/features/notifications/viewmodel/notifications_view_model.dart';
import 'package:spu_dental/features/student/student_routes.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'notifications_harness.dart';

void main() {
  group('PushMessage.fromData', () {
    test('test_sys03_push_data_gives_target_and_id', () {
      final message = PushMessage.fromData(
        title: 'Step approved',
        body: 'Your supervisor approved the step.',
        data: const {'notification_id': '42', 'type': 'step_approved', 'target': 'case:9'},
      );
      expect(message.notificationId, 42);
      expect(message.target, 'case:9');
      expect(message.title, 'Step approved');
    });

    test('test_sys03_push_without_target_or_id', () {
      final message = PushMessage.fromData(
        title: null,
        body: null,
        data: const {'notification_id': 'x', 'target': ''},
      );
      expect(message.notificationId, isNull);
      expect(message.target, isNull);
    });
  });

  testWidgets('test_nfr08_tray_notification_isolates_the_file_number', (tester) async {
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    final shown = <Object?>[];
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'show') shown.add((call.arguments as Map<Object?, Object?>)['body']);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
    );
    final notifier = FlutterLocalNotifier(channelName: 'n', channelDescription: 'd');

    await notifier.show(
      PushMessage.fromData(title: 't', body: 'الملف 2026-000013 نُقل', data: const {}),
    );

    expect(shown, ['الملف \u20682026-000013\u2069 نُقل']);
  });

  group('push handling', () {
    late FakePushMessages push;
    late FakeLocalNotifier local;

    tearDown(() async {
      await push.close();
      await local.close();
    });

    const caseMessage = PushMessage(
      notificationId: 5,
      title: 'Step approved',
      body: 'Your supervisor approved the step.',
      target: 'case:9',
    );

    test('test_sys03_foreground_push_shows_local_notification_and_refreshes_badge', () async {
      push = FakePushMessages();
      local = FakeLocalNotifier();
      final repository = FakeNotificationsRepository([notification(1)]);
      final container = notificationsContainer(repository, push: push, local: local);
      addTearDown(container.dispose);
      container.read(notificationPushProvider);
      await settle();
      expect(local.started, isTrue);
      expect(push.permissionRequests, 1);
      expect(container.read(unreadNotificationsCountProvider), 1);

      repository.items = [notification(5), ...repository.items];
      push.receive(caseMessage);
      await settle();

      expect(local.shown, [caseMessage]);
      expect(container.read(unreadNotificationsCountProvider), 2);
      expect(container.read(notificationsViewModelProvider).items.first.id, 5);
    });

    test('test_us24_tapping_a_push_opens_its_target', () async {
      push = FakePushMessages();
      local = FakeLocalNotifier();
      final navigator = FakeNavigator()..known.add('${StudentRoutes.workCards}/cases/9');
      final container = notificationsContainer(
        FakeNotificationsRepository([]),
        navigator: navigator,
        push: push,
        local: local,
      );
      addTearDown(container.dispose);
      container.read(notificationPushProvider);
      await settle();

      push.openFromTray(caseMessage); // app in the background
      await settle();
      local.tap('case:9'); // local notification shown while the app was open
      await settle();
      local.tap(null);
      await settle();

      expect(navigator.visited, [
        '${StudentRoutes.workCards}/cases/9',
        '${StudentRoutes.workCards}/cases/9',
        StudentRoutes.notifications,
      ]);
    });

    test('test_us24_push_that_started_the_app_opens_its_target', () async {
      push = FakePushMessages(
        launch: const PushMessage(notificationId: 3, title: '', body: '', target: 'ticket:3'),
      );
      local = FakeLocalNotifier();
      final navigator = FakeNavigator()..known.add('${MaintenanceRoutes.tickets}/3');
      final container = notificationsContainer(
        FakeNotificationsRepository([]),
        navigator: navigator,
        role: Role.technician,
        push: push,
        local: local,
      );
      addTearDown(container.dispose);
      container.read(notificationPushProvider);
      await settle();

      expect(navigator.visited, ['${MaintenanceRoutes.tickets}/3']);
    });

    test('test_us24_local_notification_that_started_the_app_opens_its_target', () async {
      push = FakePushMessages();
      local = FakeLocalNotifier(launch: 'patient:6');
      final navigator = FakeNavigator()..known.add('${StudentRoutes.patients}/6');
      final container = notificationsContainer(
        FakeNotificationsRepository([]),
        navigator: navigator,
        push: push,
        local: local,
      );
      addTearDown(container.dispose);
      container.read(notificationPushProvider);
      await settle();

      expect(navigator.visited, ['${StudentRoutes.patients}/6']);
    });

    test('test_us24_handler_stops_listening_when_disposed', () async {
      push = FakePushMessages();
      local = FakeLocalNotifier();
      final navigator = FakeNavigator();
      final container = notificationsContainer(
        FakeNotificationsRepository([]),
        navigator: navigator,
        push: push,
        local: local,
      );
      container.read(notificationPushProvider);
      await settle();
      container.dispose();

      push.receive(caseMessage);
      push.openFromTray(caseMessage);
      await settle();
      expect(local.shown, isEmpty);
      expect(navigator.visited, isEmpty);
    });
  });
}
