import 'package:material_ui/material_ui.dart';

import '../../core/router/placeholder_tab.dart';
import '../../core/router/role_shell.dart';
import '../profile/view/profile_view.dart';

/// The Supervisor interface (design section 10): Approvals · Referrals · Clinic today ·
/// Notifications · Profile. Each feature replaces its tab's placeholder here and adds its
/// sub-routes under the tab's path.
abstract final class SupervisorRoutes {
  static const prefix = '/supervisor/';
  static const home = approvals;
  static const approvals = '/supervisor/approvals';
  static const referrals = '/supervisor/referrals';
  static const clinicToday = '/supervisor/clinic-today';
  static const notifications = '/supervisor/notifications';
  static const profile = '/supervisor/profile';

  static final tabs = <RoleTab>[
    RoleTab(
      path: approvals,
      icon: Icons.fact_check_outlined,
      label: (l) => l.navApprovals,
      builder: (context, _) => PlaceholderTab(title: context.l10n.navApprovals),
    ),
    RoleTab(
      path: referrals,
      icon: Icons.swap_horiz,
      label: (l) => l.navReferrals,
      builder: (context, _) => PlaceholderTab(title: context.l10n.navReferrals),
    ),
    RoleTab(
      path: clinicToday,
      icon: Icons.event_seat_outlined,
      label: (l) => l.navClinicToday,
      builder: (context, _) => PlaceholderTab(title: context.l10n.navClinicToday),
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
