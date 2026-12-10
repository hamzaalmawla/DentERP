import '../../features/auth/session/model/auth_session.dart';
import '../../features/maintenance/maintenance_routes.dart';
import '../../features/student/student_routes.dart';
import '../../features/supervisor/supervisor_routes.dart';
import '../../shared/models/enums.dart';
import 'active_role.dart';
import 'app_routes.dart';

/// The home path of each app role (design section 10).
String homeOf(Role role) => switch (role) {
  Role.supervisor => SupervisorRoutes.home,
  Role.technician => MaintenanceRoutes.home,
  _ => StudentRoutes.home,
};

/// The path prefix of each app role's routes.
String _prefixOf(Role role) => switch (role) {
  Role.supervisor => SupervisorRoutes.prefix,
  Role.technician => MaintenanceRoutes.prefix,
  _ => StudentRoutes.prefix,
};

/// Where the router must send the user, or null to stay on [location]. One pure function,
/// so every guard is tested without widgets.
String? appRedirect({
  required AuthSession session,
  required Role? activeRole,
  required String location,
}) {
  String? goTo(String path) => path == location ? null : path;

  switch (session) {
    case AuthRestoring():
      return goTo(AppRoutes.loading);
    case AuthLoggedOut():
      return goTo(AppRoutes.login);
    case AuthPasswordChangeRequired():
      return goTo(AppRoutes.changePassword);
    case AuthLoggedIn(:final roles):
      final appRoles = appRolesOf(roles);
      if (appRoles.isEmpty) return goTo(AppRoutes.dashboardOnly);
      final role = appRoles.contains(activeRole)
          ? activeRole
          : (appRoles.length == 1 ? appRoles.single : null);
      if (role == null) return goTo(AppRoutes.rolePicker);
      if (location == AppRoutes.rolePicker && appRoles.length > 1) return null;
      // Only the active role's own routes are open; anything else goes to its home.
      return location.startsWith(_prefixOf(role)) ? null : homeOf(role);
  }
}
