import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/router/app_routes.dart';
import 'package:spu_dental/core/router/redirect.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/maintenance/maintenance_routes.dart';
import 'package:spu_dental/features/student/student_routes.dart';
import 'package:spu_dental/features/supervisor/supervisor_routes.dart';
import 'package:spu_dental/shared/models/enums.dart';

String? go(AuthSession session, String location, {Role? active}) =>
    appRedirect(session: session, activeRole: active, location: location);

void main() {
  group('login state', () {
    test('restoring shows the loading screen', () {
      expect(go(const AuthRestoring(), StudentRoutes.home), AppRoutes.loading);
    });

    test('logged out goes to login from anywhere', () {
      expect(go(const AuthLoggedOut(), SupervisorRoutes.approvals), AppRoutes.login);
      expect(go(const AuthLoggedOut(), AppRoutes.login), isNull);
    });

    test('a temporary password opens only the change screen', () {
      const session = AuthPasswordChangeRequired([Role.student]);
      expect(go(session, StudentRoutes.home), AppRoutes.changePassword);
      expect(go(session, AppRoutes.changePassword), isNull);
    });
  });

  group('one role goes to its home', () {
    for (final (role, home) in [
      (Role.student, StudentRoutes.home),
      (Role.supervisor, SupervisorRoutes.approvals),
      (Role.technician, MaintenanceRoutes.clinics),
    ]) {
      test('test_us04_${role.json}_lands_on_its_home', () {
        expect(go(AuthLoggedIn([role]), AppRoutes.login), home);
        expect(go(AuthLoggedIn([role]), AppRoutes.loading), home);
        expect(go(AuthLoggedIn([role]), home), isNull);
      });
    }

    test('a dashboard role next to one app role still opens the app role', () {
      expect(
        go(const AuthLoggedIn([Role.reception, Role.supervisor]), AppRoutes.login),
        SupervisorRoutes.home,
      );
    });
  });

  group('several app roles', () {
    const session = AuthLoggedIn([Role.supervisor, Role.student]);

    test('test_us04_two_roles_choose_one_in_the_picker', () {
      expect(go(session, AppRoutes.login), AppRoutes.rolePicker);
      expect(go(session, StudentRoutes.home), AppRoutes.rolePicker);
      expect(go(session, AppRoutes.rolePicker), isNull);
    });

    test('the chosen role opens its home, and the picker stays open to switch', () {
      expect(go(session, AppRoutes.rolePicker, active: Role.student), isNull);
      expect(go(session, AppRoutes.login, active: Role.student), StudentRoutes.home);
      expect(go(session, SupervisorRoutes.referrals, active: Role.supervisor), isNull);
    });

    test('a chosen role the user does not hold is ignored', () {
      expect(go(session, StudentRoutes.home, active: Role.technician), AppRoutes.rolePicker);
    });
  });

  group('guards', () {
    test('test_us04_wrong_role_goes_back_to_its_own_home', () {
      expect(
        go(const AuthLoggedIn([Role.student]), SupervisorRoutes.approvals),
        StudentRoutes.home,
      );
      expect(
        go(const AuthLoggedIn([Role.technician]), StudentRoutes.patients),
        MaintenanceRoutes.home,
      );
      expect(
        go(const AuthLoggedIn([Role.supervisor]), MaintenanceRoutes.tickets),
        SupervisorRoutes.home,
      );
      const two = AuthLoggedIn([Role.supervisor, Role.student]);
      expect(go(two, SupervisorRoutes.approvals, active: Role.student), StudentRoutes.home);
    });

    test('a single-role user cannot stay on the picker', () {
      expect(go(const AuthLoggedIn([Role.student]), AppRoutes.rolePicker), StudentRoutes.home);
    });

    test('the dashboard-only screen is closed to app roles', () {
      expect(go(const AuthLoggedIn([Role.student]), AppRoutes.dashboardOnly), StudentRoutes.home);
    });
  });

  group('dashboard roles', () {
    for (final role in [Role.dean, Role.reception, Role.management, Role.superAdmin]) {
      test('test_us04_${role.json}_is_told_to_use_the_dashboard', () {
        expect(go(AuthLoggedIn([role]), AppRoutes.login), AppRoutes.dashboardOnly);
        expect(go(AuthLoggedIn([role]), StudentRoutes.home), AppRoutes.dashboardOnly);
        expect(go(AuthLoggedIn([role]), AppRoutes.dashboardOnly), isNull);
      });
    }
  });
}
