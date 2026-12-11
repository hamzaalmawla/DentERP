import 'package:material_ui/material_ui.dart';

import '../../core/router/placeholder_tab.dart';
import '../../core/router/role_shell.dart';
import '../profile/view/profile_view.dart';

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

  static final tabs = <RoleTab>[
    RoleTab(
      path: home,
      icon: Icons.home_outlined,
      label: (l) => l.navHome,
      builder: (context, _) => PlaceholderTab(title: context.l10n.navHome),
    ),
    RoleTab(
      path: patients,
      icon: Icons.people_outline,
      label: (l) => l.navPatients,
      builder: (context, _) => PlaceholderTab(title: context.l10n.navPatients),
    ),
    RoleTab(
      path: workCards,
      icon: Icons.assignment_outlined,
      label: (l) => l.navWorkCards,
      builder: (context, _) => PlaceholderTab(title: context.l10n.navWorkCards),
    ),
    RoleTab(
      path: notifications,
      icon: Icons.notifications_outlined,
      label: (l) => l.navNotifications,
      builder: (context, _) => PlaceholderTab(title: context.l10n.navNotifications),
    ),
    RoleTab(
      path: profile,
      icon: Icons.person_outline,
      label: (l) => l.navProfile,
      builder: (_, _) => const ProfileView(),
    ),
  ];
}
