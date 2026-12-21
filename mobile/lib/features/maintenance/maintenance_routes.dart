import 'package:material_ui/material_ui.dart';

import '../../core/router/placeholder_tab.dart';
import '../../core/router/role_shell.dart';
import '../notifications/view/notifications_badge.dart';
import '../notifications/view/notifications_tab.dart';
import '../profile/view/profile_view.dart';
import 'chairs/view/maintenance_clinics_view.dart';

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
      builder: (_, _) => const MaintenanceClinicsView(),
    ),
    RoleTab(
      path: tickets,
      icon: Icons.build_outlined,
      label: (l) => l.navTickets,
      builder: (context, _) => PlaceholderTab(title: context.l10n.navTickets),
    ),
    notificationsRoleTab(notifications).withIconWrapper(_badged),
    RoleTab(
      path: profile,
      icon: Icons.person_outline,
      label: (l) => l.navProfile,
      builder: (_, _) => const ProfileView(),
    ),
  ];

  /// The Notifications tab icon with the unread count (US-24).
  static Widget _badged(Widget icon) => NotificationsBadge(child: icon);
}
