import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/theme/app_theme.dart';
import 'package:spu_dental/core/theme/book_pages_border.dart';
import 'package:spu_dental/features/profile/view/signed_in_title.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/auth.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'fake_profile.dart';

void main() {
  Future<void> show(
    WidgetTester tester, {
    Profile? profile,
    Role role = Role.student,
    Role? chosen,
    List<Role>? roles,
    Locale locale = const Locale('ar'),
  }) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileOverride(
            profile: profile,
            role: role,
            chosen: chosen,
            roles: roles,
            locale: locale,
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: Scaffold(
            appBar: AppBar(
              toolbarHeight: SignedInTitle.toolbarHeight,
              title: const SignedInTitle(title: 'HOME'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the name and the role of the logged-in user in Arabic', (tester) async {
    final ar = lookupAppLocalizations(const Locale('ar'));
    await show(tester, profile: profileOf());

    expect(find.text('سارة الخطيب'), findsOneWidget);
    expect(find.text(ar.roleStudent), findsOneWidget);
    expect(find.text('HOME'), findsNothing);
    expect(
      Directionality.of(tester.element(find.byKey(const ValueKey('signedIn.name')))),
      TextDirection.rtl,
    );
  });

  testWidgets('shows the English name and role in English', (tester) async {
    final en = lookupAppLocalizations(const Locale('en'));
    const locale = Locale('en');
    await show(tester, profile: profileOf(), role: Role.supervisor, locale: locale);

    expect(find.text('Sara Khatib'), findsOneWidget);
    expect(find.text(en.roleSupervisor), findsOneWidget);
  });

  testWidgets('a user with several roles sees the one they chose', (tester) async {
    final ar = lookupAppLocalizations(const Locale('ar'));
    await show(
      tester,
      profile: profileOf(),
      roles: const [Role.student, Role.supervisor],
      chosen: Role.supervisor,
    );

    expect(find.text(ar.roleSupervisor), findsOneWidget);
    expect(find.text(ar.roleStudent), findsNothing);
  });

  testWidgets('the initial is of the name, not of the title before it', (tester) async {
    await show(tester, profile: profileOf(ar: 'د. أحمد درويش'), role: Role.supervisor);

    expect(tester.widget<Text>(find.byKey(const ValueKey('signedIn.initial'))).data, 'أ');
  });

  testWidgets('shows the screen title while the profile is not there', (tester) async {
    await show(tester);

    expect(find.text('HOME'), findsOneWidget);
    expect(find.byKey(const ValueKey('signedIn.name')), findsNothing);
  });

  testWidgets('a very long name stays on one line, over the pages of the bar', (tester) async {
    await show(tester, profile: profileOf(ar: 'عبد الرحمن محمد نور الدين الحمصي الدمشقي الكبير'));

    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byKey(const ValueKey('signedIn.role'))).bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(AppBar)).bottom - BookPagesBorder.depth * .6),
    );
  });
}
