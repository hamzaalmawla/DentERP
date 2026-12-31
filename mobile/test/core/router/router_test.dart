import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spu_dental/app.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/core/router/dashboard_only_view.dart';
import 'package:spu_dental/core/router/role_picker_view.dart';
import 'package:spu_dental/core/router/role_shell.dart';
import 'package:spu_dental/features/auth/login/view/login_view.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/features/profile/view/profile_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/enums.dart';

/// A session that starts in [initial] and logs out without the network.
class _FakeSession extends AuthSessionController {
  _FakeSession(this.initial);

  final AuthSession initial;

  @override
  AuthSession build() => initial;

  @override
  Future<void> logout() async => state = const AuthLoggedOut();
}

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));

  Future<ProviderContainer> start(WidgetTester tester, AuthSession session) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: [authSessionProvider.overrideWith(() => _FakeSession(session))],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SpuDentalApp()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  List<String> tabLabels(WidgetTester tester) => tester
      .widgetList<NavigationDestination>(find.byType(NavigationDestination))
      .map((d) => d.label)
      .toList();

  testWidgets('test_us04_student_sees_the_student_tabs_in_arabic_rtl', (tester) async {
    await start(tester, const AuthLoggedIn([Role.student]));

    expect(find.byType(RoleShell), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(RoleShell))), TextDirection.rtl);
    expect(tabLabels(tester), [
      ar.navHome,
      ar.navPatients,
      ar.navWorkCards,
      ar.navNotifications,
      ar.navProfile,
    ]);
    await tester.tap(find.text(ar.navWorkCards));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, ar.navWorkCards), findsOneWidget);
  });

  testWidgets('supervisor and technician see their own tabs', (tester) async {
    await start(tester, const AuthLoggedIn([Role.supervisor]));
    expect(tabLabels(tester), [
      ar.navApprovals,
      ar.navReferrals,
      ar.navClinicToday,
      ar.navNotifications,
      ar.navProfile,
    ]);

    await start(tester, const AuthLoggedIn([Role.technician]));
    expect(tabLabels(tester), [ar.navClinics, ar.navTickets, ar.navNotifications, ar.navProfile]);
  });

  testWidgets('test_us04_two_roles_pick_then_switch_from_the_profile', (tester) async {
    final container = await start(tester, const AuthLoggedIn([Role.student, Role.supervisor]));
    expect(find.byType(RolePickerView), findsOneWidget);

    await tester.tap(find.text(ar.roleSupervisor));
    await tester.pumpAndSettle();
    expect(tabLabels(tester).first, ar.navApprovals);
    expect(container.read(apiActiveRoleProvider), 'supervisor');

    await tester.tap(find.text(ar.navProfile));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ar.routerSwitchRole));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ar.roleStudent));
    await tester.pumpAndSettle();
    expect(tabLabels(tester).first, ar.navHome);
    expect(container.read(apiActiveRoleProvider), 'student');
  });

  testWidgets('test_us04_reception_gets_the_use_the_dashboard_screen', (tester) async {
    await start(tester, const AuthLoggedIn([Role.reception]));
    expect(find.byType(DashboardOnlyView), findsOneWidget);
    expect(find.text(ar.routerDashboardOnlyMessage), findsOneWidget);
  });

  testWidgets('logging out from the profile returns to login', (tester) async {
    final container = await start(tester, const AuthLoggedIn([Role.technician]));
    await tester.tap(find.text(ar.navProfile));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('profile.logout')),
      100,
      scrollable: find
          .descendant(of: find.byType(ProfileView), matching: find.byType(Scrollable))
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(ar.sessionLogout));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, ar.sessionLogout));
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);
    expect(container.read(apiActiveRoleProvider), isNull);
  });
}
