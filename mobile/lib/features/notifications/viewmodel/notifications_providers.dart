import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/router/active_role.dart';
import '../../../core/router/app_router.dart';
import '../../../core/startup/push_startup.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/models/enums.dart';
import '../../auth/session/model/auth_session.dart';
import '../../auth/session/viewmodel/auth_session_controller.dart';
import '../model/notification_push.dart';
import '../model/notification_target.dart';
import '../model/notifications_repository.dart';
import 'notifications_view_model.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => ApiNotificationsRepository(ref.watch(apiClientProvider)),
);

/// The app's router, as the notifications feature uses it. Tests override it with a fake.
final notificationNavigatorProvider = Provider<NotificationNavigator>(
  (ref) => GoRouterNotificationNavigator(ref.watch(appRouterProvider)),
);

/// The interface notifications open in, by the router's rule (`appRedirect`): the role
/// chosen in the role picker, or the only app role of a user who has one.
final notificationInterfaceRoleProvider = Provider<Role?>((ref) {
  final session = ref.watch(authSessionProvider);
  if (session is! AuthLoggedIn) return null;
  final roles = appRolesOf(session.roles);
  final active = ref.watch(activeAppRoleProvider);
  if (roles.contains(active)) return active;
  return roles.length == 1 ? roles.single : null;
});

/// Opens notification targets in the active interface.
final notificationOpenerProvider = Provider<NotificationOpener>((ref) {
  final opener = NotificationOpener(ref.watch(notificationNavigatorProvider));
  ref.listen<Role?>(
    notificationInterfaceRoleProvider,
    (_, role) => opener.roleChanged(role),
    fireImmediately: true,
  );
  return opener;
});

/// Push messages: on only in push builds (`--dart-define=PUSH_ENABLED=true`, which need the
/// Firebase project file). Tests override it with a fake.
final pushMessagesProvider = Provider<PushMessages>(
  (ref) => pushEnabled ? const FirebasePushMessages() : const DisabledPushMessages(),
);

/// Tray notifications for pushes that arrive while the app is open. The Android channel is
/// named in the app's language at start.
final localNotifierProvider = Provider<LocalNotifier>((ref) {
  if (!pushEnabled) return const DisabledLocalNotifier();
  final l10n = lookupAppLocalizations(Locale(ref.read(apiLanguageProvider)));
  return FlutterLocalNotifier(
    channelName: l10n.notificationsChannelName,
    channelDescription: l10n.notificationsChannelDescription,
  );
});

/// Handles push messages for the app's whole life: a push that arrives while the app is open
/// is shown and refreshes the list and badge; tapping one opens its target. SpuDentalApp
/// must watch it (see the task's Evidence: wiring is a follow-up outside this feature).
final notificationPushProvider = Provider<NotificationPushHandler>((ref) {
  final opener = ref.watch(notificationOpenerProvider);
  final handler = NotificationPushHandler(
    messages: ref.watch(pushMessagesProvider),
    local: ref.watch(localNotifierProvider),
    open: opener.open,
    refresh: () => ref.read(notificationsViewModelProvider.notifier).refresh().ignore(),
  );
  handler.start().ignore();
  ref.onDispose(() => handler.dispose().ignore());
  return handler;
});
