import 'package:material_ui/material_ui.dart';

import '../../../core/router/role_shell.dart';
import 'notifications_view.dart';

/// The Notifications tab of a role's interface at [path], for the area routes files
/// (`StudentRoutes`, `SupervisorRoutes`, `MaintenanceRoutes`) to use in place of the
/// placeholder.
RoleTab notificationsRoleTab(String path) => RoleTab(
  path: path,
  icon: Icons.notifications_outlined,
  label: (l) => l.navNotifications,
  builder: (_, _) => const NotificationsView(),
);
