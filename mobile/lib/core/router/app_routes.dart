/// The paths outside the role shells. Each area's paths are in its routes file
/// (`features/<area>/<area>_routes.dart`).
abstract final class AppRoutes {
  /// Reading the saved session on start.
  static const loading = '/loading';
  static const login = '/login';
  static const changePassword = '/password';

  /// Choose the interface when the user has several app roles.
  static const rolePicker = '/roles';

  /// For a role that works only in the web dashboard (reception, management, super admin).
  static const dashboardOnly = '/dashboard-only';
}
