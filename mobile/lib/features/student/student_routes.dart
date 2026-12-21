import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/role_shell.dart';
import '../../shared/models/notifications.dart';
import '../notifications/view/notifications_badge.dart';
import '../notifications/view/notifications_tab.dart';
import '../notifications/viewmodel/notifications_view_model.dart';
import '../profile/view/profile_view.dart';
import 'home/view/student_home_view.dart';
import 'patients/patients_routes.dart';
import 'patients/view/my_patients_view.dart';
import 'schedule/view/schedule_view.dart';
import 'workcards/view/work_cards_routes.dart';

/// The Student interface (design section 10): Home · Patients · Work cards ·
/// Notifications · Profile. Each feature replaces its tab's placeholder here and adds its
/// sub-routes under the tab's path.
abstract final class StudentRoutes {
  static const prefix = '/student/';
  static const home = '/student/home';
  static const patients = '/student/patients';
  static const workCards = '/student/work-cards';
  static const notifications = '/student/notifications';
  static const profile = '/student/profile';

  /// My schedule, from the Home (ST-12).
  static const schedule = '$home/schedule';

  static final tabs = <RoleTab>[
    RoleTab(
      path: home,
      icon: Icons.home_outlined,
      label: (l) => l.navHome,
      // Diagnoses (P2.5a) and cases (P2.5b) have no student screen yet, so their rows open
      // nothing; their callbacks are added with those screens.
      builder: (context, _) => StudentHomeView(
        onOpenSchedule: () => context.push<void>(schedule).ignore(),
        onOpenNotification: (notification) =>
            _openNotification(context, notification),
        onOpenNotifications: () => context.go(notifications),
      ),
      routes: [
        GoRoute(path: 'schedule', builder: (_, _) => const ScheduleView()),
      ],
    ),
    RoleTab(
      path: patients,
      icon: Icons.people_outline,
      label: (l) => l.navPatients,
      builder: (_, _) => const MyPatientsView(),
      routes: PatientsRoutes.routes,
    ),
    WorkCardsRoutes.roleTab,
    notificationsRoleTab(notifications).withIconWrapper(_badged),
    RoleTab(
      path: profile,
      icon: Icons.person_outline,
      label: (l) => l.navProfile,
      builder: (_, _) => const ProfileView(),
    ),
  ];

  /// Opens what [notification] is about (or the Notifications tab when the app has no
  /// screen for it) and marks it as read, as the Notifications tab does.
  static void _openNotification(
    BuildContext context,
    AppNotification notification,
  ) => ProviderScope.containerOf(
    context,
    listen: false,
  ).read(notificationsViewModelProvider.notifier).open(notification).ignore();

  /// The Notifications tab icon with the unread count (US-24).
  static Widget _badged(Widget icon) => NotificationsBadge(child: icon);
}
