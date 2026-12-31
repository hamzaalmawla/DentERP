import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spu_dental/app.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/core/router/active_role.dart';
import 'package:spu_dental/core/router/role_picker_view.dart';
import 'package:spu_dental/features/auth/login/view/login_view.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/features/profile/model/push_token_source.dart';
import 'package:spu_dental/features/profile/view/profile_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'profile_harness.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  Future<ProviderContainer> start(
    WidgetTester tester,
    ProfileBackend backend, {
    AuthSession session = const AuthLoggedIn([Role.student]),
    PushTokenSource push = const DisabledPushTokenSource(),
  }) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: profileOverrides(session: session, push: push),
    );
    addTearDown(container.dispose);
    container.read(dioProvider).httpClientAdapter = backend.adapter;
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SpuDentalApp()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> openProfile(WidgetTester tester, AppLocalizations l10n) async {
    await tester.tap(find.text(l10n.navProfile));
    await tester.pumpAndSettle();
  }

  List<String> tabLabels(WidgetTester tester) => tester
      .widgetList<NavigationDestination>(find.byType(NavigationDestination))
      .map((d) => d.label)
      .toList();

  testWidgets('test_st15_profile_shows_name_and_roles_in_arabic_rtl', (tester) async {
    await start(tester, ProfileBackend());
    await openProfile(tester, ar);

    expect(find.byType(ProfileView), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(ProfileView))), TextDirection.rtl);
    expect(find.text('لينا خوري'), findsOneWidget);
    expect(find.textContaining('lina.k'), findsOneWidget);
    expect(find.textContaining('20231234'), findsOneWidget);
    expect(find.text(ar.roleStudent), findsOneWidget);
    // One app role: nothing to switch to.
    expect(find.text(ar.routerSwitchRole), findsNothing);
  });

  testWidgets('test_st15_profile_works_for_every_app_role', (tester) async {
    for (final (role, json) in [
      (Role.student, 'student'),
      (Role.supervisor, 'supervisor'),
      (Role.technician, 'technician'),
    ]) {
      await start(
        tester,
        ProfileBackend(profile: FakeResponse(200, profileBody(roles: [json]))),
        session: AuthLoggedIn([role]),
      );
      expect(tabLabels(tester).last, ar.navProfile);
      await openProfile(tester, ar);
      expect(find.byType(ProfileView), findsOneWidget, reason: json);
      expect(find.text('لينا خوري'), findsOneWidget, reason: json);
      expect(find.byKey(const ValueKey('profile.logout')), findsOneWidget, reason: json);
    }
  });

  testWidgets('test_st15_switch_role_changes_x_active_role_and_the_shell', (tester) async {
    final container = await start(
      tester,
      ProfileBackend(profile: FakeResponse(200, profileBody(roles: ['student', 'supervisor']))),
      session: const AuthLoggedIn([Role.student, Role.supervisor]),
    );
    await tester.tap(find.text(ar.roleStudent));
    await tester.pumpAndSettle();
    expect(container.read(apiActiveRoleProvider), 'student');
    expect(tabLabels(tester).first, ar.navHome);

    await openProfile(tester, ar);
    expect(find.text(ar.profileActiveRole(ar.roleStudent)), findsOneWidget);
    await tester.tap(find.text(ar.routerSwitchRole));
    await tester.pumpAndSettle();
    expect(find.byType(RolePickerView), findsOneWidget);
    await tester.tap(find.text(ar.roleSupervisor));
    await tester.pumpAndSettle();

    expect(container.read(activeAppRoleProvider), Role.supervisor);
    expect(container.read(apiActiveRoleProvider), 'supervisor');
    expect(tabLabels(tester).first, ar.navApprovals);
  });

  testWidgets('test_st15_language_switch_turns_the_app_english_ltr', (tester) async {
    final container = await start(tester, ProfileBackend());
    await openProfile(tester, ar);

    await tester.tap(find.text(ar.languageNameEnglish));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, en.navProfile), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(ProfileView))), TextDirection.ltr);
    expect(find.text('Lina Khoury'), findsOneWidget);
    expect(container.read(apiLanguageProvider), 'en');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('core.locale.languageCode'), 'en');
  });

  testWidgets('test_st15_logout_after_confirmation_returns_to_login', (tester) async {
    await start(tester, ProfileBackend(), session: const AuthLoggedIn([Role.technician]));
    await openProfile(tester, ar);

    await tester.tap(find.byKey(const ValueKey('profile.logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, ar.sessionLogout));
    await tester.pumpAndSettle();

    expect(find.byType(LoginView), findsOneWidget);
  });

  /// Lina opens her profile and logs out; then another user logs in on the same phone.
  Future<void> secondUserLogsIn(WidgetTester tester, FakeResponse secondProfile) async {
    final backend = ProfileBackend();
    final container = await start(tester, backend);
    await openProfile(tester, ar);
    expect(find.text('لينا خوري'), findsOneWidget);

    final session = container.read(authSessionProvider.notifier) as FakeSession;
    await session.logout();
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);

    backend.profile = secondProfile;
    session.set(const AuthLoggedIn([Role.student]));
    await tester.pumpAndSettle();
    await openProfile(tester, ar);
    expect(find.byType(ProfileView), findsOneWidget);
  }

  testWidgets('test_st15_the_next_user_sees_their_own_profile', (tester) async {
    await secondUserLogsIn(
      tester,
      FakeResponse(200, {
        ...profileBody(),
        'id': 8,
        'username': 'sami.h',
        'full_name_ar': 'سامي حداد',
        'full_name_en': 'Sami Haddad',
      }),
    );

    expect(find.text('سامي حداد'), findsOneWidget);
    expect(find.text('لينا خوري'), findsNothing);
  });

  testWidgets('the previous user is not shown when the next profile fails to load', (
    tester,
  ) async {
    await secondUserLogsIn(tester, FakeResponse(500, errorBody('server_error')));

    expect(find.byKey(const ValueKey('profile.error')), findsOneWidget);
    expect(find.text('لينا خوري'), findsNothing);
  });

  testWidgets('a failed profile load shows the error and retries; settings stay usable', (
    tester,
  ) async {
    final backend = ProfileBackend(profile: FakeResponse(503, errorBody('server_error')));
    await start(tester, backend);
    await openProfile(tester, ar);

    expect(find.byKey(const ValueKey('profile.error')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile.language')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('profile.logout')),
      100,
      scrollable: find
          .descendant(of: find.byType(ProfileView), matching: find.byType(Scrollable))
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile.logout')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(ar.widgetsRetry),
      -100,
      scrollable: find
          .descendant(of: find.byType(ProfileView), matching: find.byType(Scrollable))
          .first,
    );
    await tester.pumpAndSettle();
    backend.profile = FakeResponse(200, profileBody());
    await tester.tap(find.text(ar.widgetsRetry));
    await tester.pumpAndSettle();
    expect(find.text('لينا خوري'), findsOneWidget);
  });

  testWidgets('test_sys03_the_app_registers_the_push_token_after_login', (tester) async {
    final push = FakePushTokenSource('fcm-9');
    addTearDown(push.close);
    final backend = ProfileBackend();
    await start(tester, backend, push: push);

    expect(backend.registrations, hasLength(1));
    expect(backend.registrations.single.headers['Accept-Language'], 'ar');
  });
}
