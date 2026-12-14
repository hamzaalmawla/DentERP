import 'package:material_ui/material_ui.dart';

import '../../core/router/placeholder_tab.dart';
import '../../core/router/role_shell.dart';
import '../profile/view/profile_view.dart';

/// The Maintenance interface (design section 10): Clinics · Tickets · Notifications ·
/// Profile. Each feature replaces its tab's placeholder here and adds its sub-routes under
/// the tab's path.
abstract final class MaintenanceRoutes {
  static const prefix = '/maintenance/';
  static const home = clinics;
  static const clinics = '/maintenance/clinics';
  static const tickets = '/maintenance/tickets';
  static const notifications = '/maintenance/notifications';
  static const profile = '/maintenance/profile';

  static final tabs = <RoleTab>[
    RoleTab(
      path: clinics,
      icon: Icons.domain_outlined,
      label: (l) => l.navClinics,
      builder: (context, _) => PlaceholderTab(title: context.l10n.navClinics),
    ),
    RoleTab(
      path: tickets,
      icon: Icons.build_outlined,
      label: (l) => l.navTickets,
      builder: (context, _) => PlaceholderTab(title: context.l10n.navTickets),
    ),
    RoleTab(
      path: notifications,
      icon: Icons.notifications_outlined,
      label: (l) => l.navNotifications,
      builder: (context, _) =>
          PlaceholderTab(title: context.l10n.navNotifications),
    ),
    RoleTab(
      path: profile,
      icon: Icons.person_outline,
      label: (l) => l.navProfile,
      builder: (_, _) => const ProfileView(),
    ),
  ];
}
