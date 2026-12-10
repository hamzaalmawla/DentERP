import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/theme/app_theme.dart';
import 'package:spu_dental/features/auth/login/view/login_view.dart';
import 'package:spu_dental/features/auth/password/view/change_password_view.dart';
import 'package:spu_dental/features/auth/session/view/auth_gate.dart';
import 'package:spu_dental/features/auth/session/view/signed_in_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';

import 'auth_harness.dart';

Widget _app(ProviderContainer container) => UncontrolledProviderScope(
  container: container,
  child: MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: const AuthGate(),
  ),
);

/// Taps [key] and lets the fake API answer (dio's request runs on timers).
Future<void> _tapAndWait(WidgetTester tester, Key key) async {
  await tester.pump();
  await tester.tap(find.byKey(key));
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
  await tester.pumpAndSettle();
}

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));

  testWidgets('test_us04_locked_notice_in_arabic_right_to_left', (tester) async {
    final now = DateTime.now();
    final backend = AuthBackend({
      'auth/login/': (_) => FakeResponse(403, {
        'code': 'account_locked',
        'message': '',
        'details': {'locked_until': now.add(const Duration(minutes: 15)).toUtc().toIso8601String()},
      }),
    });
    final container = authContainer(backend, clock: () => now);
    addTearDown(container.dispose);
    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    expect(Directionality.of(tester.element(find.byType(LoginView))), TextDirection.rtl);
    await tester.enterText(find.byKey(const ValueKey('login.username')), 'demo');
    await tester.enterText(find.byKey(const ValueKey('login.password')), 'bad');
    await _tapAndWait(tester, const ValueKey('login.submit'));

    final notice = find.byKey(const ValueKey('login.locked'));
    expect(notice, findsOneWidget);
    expect(find.descendant(of: notice, matching: find.textContaining('15')), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byKey(const ValueKey('login.submit')));
    expect(button.onPressed, isNull);
    // Stop the countdown timer.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('test_us04_temporary_password_then_home_then_logout', (tester) async {
    final backend = AuthBackend({
      'auth/login/': (_) => FakeResponse(200, loginBody(mustChange: true)),
      'me/password/': (_) => const FakeResponse(200, {'access': 'a2', 'refresh': 'r2'}),
      'auth/logout/': (_) => const FakeResponse(204),
    });
    final container = authContainer(backend);
    addTearDown(container.dispose);
    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('login.username')), 'demo');
    await tester.enterText(find.byKey(const ValueKey('login.password')), 'temp');
    await _tapAndWait(tester, const ValueKey('login.submit'));
    expect(find.byType(ChangePasswordView), findsOneWidget);
    expect(find.text(ar.passwordExplanation), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('password.current')), 'temp');
    await tester.enterText(find.byKey(const ValueKey('password.new')), 'New-pass-1');
    await tester.enterText(find.byKey(const ValueKey('password.confirm')), 'New-pass-1');
    await _tapAndWait(tester, const ValueKey('password.submit'));
    expect(find.byType(SignedInView), findsOneWidget);
    expect(find.text(ar.roleStudent), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('session.logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, ar.sessionLogout));
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);
  });
}
