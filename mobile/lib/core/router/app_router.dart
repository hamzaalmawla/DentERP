import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/login/view/login_view.dart';
import '../../features/auth/password/view/change_password_view.dart';
import '../../features/auth/session/viewmodel/auth_session_controller.dart';
import '../../features/maintenance/maintenance_routes.dart';
import '../../features/student/student_routes.dart';
import '../../features/supervisor/supervisor_routes.dart';
import '../../shared/widgets/widgets.dart';
import 'active_role.dart';
import 'app_routes.dart';
import 'dashboard_only_view.dart';
import 'redirect.dart';
import 'role_picker_view.dart';
import 'role_shell.dart';

/// The app's one router. It follows the login state and the active role: every change runs
/// [appRedirect] again, so a user only ever sees the screens of their state and role.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authSessionProvider, (_, _) => refresh.value++);
  ref.listen(activeAppRoleProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.loading,
    refreshListenable: refresh,
    redirect: (context, state) => appRedirect(
      session: ref.read(authSessionProvider),
      activeRole: ref.read(activeAppRoleProvider),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.loading,
        builder: (_, _) => const Scaffold(body: LoadingState()),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginView()),
      GoRoute(path: AppRoutes.changePassword, builder: (_, _) => const ChangePasswordView()),
      GoRoute(path: AppRoutes.rolePicker, builder: (_, _) => const RolePickerView()),
      GoRoute(path: AppRoutes.dashboardOnly, builder: (_, _) => const DashboardOnlyView()),
      roleShellRoute(StudentRoutes.tabs),
      roleShellRoute(SupervisorRoutes.tabs),
      roleShellRoute(MaintenanceRoutes.tabs),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
