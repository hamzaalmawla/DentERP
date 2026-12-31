import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spu_dental/app.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/core/l10n/locale_controller.dart';
import 'package:spu_dental/core/local_work/local_work.dart';
import 'package:spu_dental/features/auth/login/view/login_view.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/features/profile/view/profile_view.dart';
import 'package:spu_dental/features/unsent/view/unsent_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/widgets/confirm_dialog.dart';

import '../../core/api/fake_adapter.dart';
import '../../core/api/test_tokens.dart';

/// Logs out without the network.
class _FakeSession extends AuthSessionController {
  _FakeSession(this.initial);

  final AuthSession initial;

  @override
  AuthSession build() => initial;

  @override
  Future<void> logout() async => state = const AuthLoggedOut();
}

/// User 7 has unsent work, or not.
class _FakeWork implements LocalWork {
  _FakeWork({required this.unsent});

  final bool unsent;

  @override
  Future<bool> hasUnsent(int userId) async => unsent && userId == 7;

  @override
  Future<List<KeptWork>> kept(int userId) async => const [];

  @override
  Future<void> deleteFinished() async {}

  @override
  Future<void> resume() async {}
}

/// The three places a user logs out from (ST-15): the profile, the tile of the screens
/// without one, and the forced password change.
void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  Future<ProviderContainer> start(
    WidgetTester tester,
    AuthSession session, {
    required bool unsent,
  }) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: [
        authSessionProvider.overrideWith(() => _FakeSession(session)),
        tokenStoreProvider.overrideWithValue(InMemoryTokenStore(tokensOf(7))),
        localWorkProvider.overrideWithValue([_FakeWork(unsent: unsent)]),
      ],
    );
    addTearDown(container.dispose);
    container.read(dioProvider).httpClientAdapter = FakeAdapter(
      (_) async => FakeResponse(404, errorBody('not_found')),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SpuDentalApp()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> tapLogout(WidgetTester tester) async {
    await tester.tap(find.text(ar.sessionLogout));
    await tester.pumpAndSettle();
  }

  Future<void> openProfile(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('home.profile')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('profile.logout')),
      100,
      scrollable: find
          .descendant(of: find.byType(ProfileView), matching: find.byType(Scrollable))
          .first,
    );
    await tester.pumpAndSettle();
  }

  /// Warned in Arabic: cancel stays, then log out leaves.
  Future<void> expectWarning(WidgetTester tester) async {
    await tapLogout(tester);
    expect(find.text(ar.sessionLogoutUnsentTitle), findsOneWidget);
    expect(find.text(ar.sessionLogoutUnsentMessage), findsOneWidget);
    expect(find.text(ar.sessionLogoutConfirm), findsNothing);
    expect(Directionality.of(tester.element(find.byType(ConfirmDialog))), TextDirection.rtl);
    await tester.tap(find.text(ar.widgetsCancel));
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsNothing);

    await tapLogout(tester);
    await tester.tap(find.widgetWithText(FilledButton, ar.sessionLogout));
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);
  }

  Future<void> expectUsualQuestion(WidgetTester tester) async {
    await tapLogout(tester);
    expect(find.text(ar.sessionLogoutConfirm), findsOneWidget);
    expect(find.text(ar.sessionLogoutUnsentMessage), findsNothing);
    expect(find.text(ar.sessionLogoutUnsentShow), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, ar.sessionLogout));
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);
  }

  testWidgets('test_st15_profile_warns_about_unsent_work_and_can_be_cancelled', (tester) async {
    await start(tester, const AuthLoggedIn([Role.technician]), unsent: true);
    await openProfile(tester);
    await expectWarning(tester);
  });

  testWidgets('the warning opens the list of what is not sent, and nobody is logged out', (
    tester,
  ) async {
    await start(tester, const AuthLoggedIn([Role.technician]), unsent: true);
    await openProfile(tester);
    await tapLogout(tester);
    await tester.tap(find.text(ar.sessionLogoutUnsentShow));
    await tester.pumpAndSettle();
    expect(find.byType(UnsentView), findsOneWidget);
    expect(find.byType(ConfirmDialog), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile.logout')), findsOneWidget);
  });

  testWidgets('the profile opens the list too', (tester) async {
    await start(tester, const AuthLoggedIn([Role.technician]), unsent: false);
    await openProfile(tester);
    await tester.tap(find.byKey(const ValueKey('profile.unsent')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('unsent.empty')), findsOneWidget);
  });

  testWidgets('with nothing unsent the profile asks as before', (tester) async {
    await start(tester, const AuthLoggedIn([Role.technician]), unsent: false);
    await openProfile(tester);
    await expectUsualQuestion(tester);
  });

  testWidgets('the logout tile warns too', (tester) async {
    await start(tester, const AuthLoggedIn([Role.reception]), unsent: true);
    await expectWarning(tester);
  });

  testWidgets('with nothing unsent the tile asks as before', (tester) async {
    await start(tester, const AuthLoggedIn([Role.reception]), unsent: false);
    await expectUsualQuestion(tester);
  });

  testWidgets('the password change warns too', (tester) async {
    await start(tester, const AuthPasswordChangeRequired([Role.student]), unsent: true);
    await expectWarning(tester);
  });

  testWidgets('with nothing unsent the password change logs out at once', (tester) async {
    await start(tester, const AuthPasswordChangeRequired([Role.student]), unsent: false);
    await tapLogout(tester);
    expect(find.byType(ConfirmDialog), findsNothing);
    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('the warning in English, on a small phone with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 480)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final container = await start(
      tester,
      const AuthPasswordChangeRequired([Role.student]),
      unsent: true,
    );
    await container.read(localeControllerProvider.notifier).setLocale(const Locale('en'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.sessionLogout));
    await tester.pumpAndSettle();
    expect(find.text(en.sessionLogoutUnsentMessage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
