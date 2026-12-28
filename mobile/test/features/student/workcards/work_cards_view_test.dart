import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/api_error_messages.dart';
import 'package:spu_dental/core/theme/app_theme.dart';
import 'package:spu_dental/features/student/student_routes.dart';
import 'package:spu_dental/features/student/workcards/model/work_card_progress.dart';
import 'package:spu_dental/features/student/workcards/view/work_card_detail_view.dart';
import 'package:spu_dental/features/student/workcards/view/work_card_title.dart';
import 'package:spu_dental/features/student/workcards/view/work_cards_list_view.dart';
import 'package:spu_dental/features/student/workcards/view/work_cards_routes.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/workcards.dart';

import '../../../shared/text/drawn_order.dart';
import 'workcards_fixtures.dart';

void main() {
  /// The Work cards tab and its sub-routes in a localized app, starting at [location].
  Future<void> start(
    WidgetTester tester,
    FakeWorkCardsRepository repository, {
    Locale locale = const Locale('ar'),
    String location = StudentRoutes.workCards,
    bool lookupsFail = false,
  }) async {
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: StudentRoutes.workCards,
          builder: WorkCardsRoutes.tab,
          routes: WorkCardsRoutes.routes,
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: workcardsOverrides(repository, locale: locale, lookupsFail: lookupsFail),
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  // Each name is isolated, so "2026-2027" does not turn around next to Arabic text.
  String isolated(String text) => '\u2068$text\u2069';
  // The year inside the term's name is isolated again, as the name can have Arabic words.
  final fall = '${isolated('2026-2027')} Fall';
  final arabicTitle = ar.workcardsCourseTitle(isolated('مداواة لبية سريرية'), isolated(fall));
  final englishTitle = en.workcardsCourseTitle(isolated('Clinical Endodontics'), isolated(fall));

  testWidgets('test_st07_list_shows_each_card_with_done_of_required_in_arabic_rtl', (tester) async {
    await start(tester, FakeWorkCardsRepository());

    expect(find.byType(WorkCardsListView), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(WorkCardsListView))), TextDirection.rtl);
    expect(find.text(ar.navWorkCards), findsOneWidget);
    expect(find.text(arabicTitle), findsOneWidget);
    expect(find.text(ar.workcardsCardTitle('E-401')), findsOneWidget);
    expect(find.text(ar.workcardsDoneOfRequired(3, 6)), findsOneWidget);
  });

  testWidgets('test_us08_list_shows_done_of_required_per_case_type', (tester) async {
    await start(tester, FakeWorkCardsRepository());

    expect(find.text('معالجة لبية أمامية'), findsOneWidget);
    expect(find.text(ar.workcardsDoneOfRequired(2, 3)), findsOneWidget);
    expect(find.text('معالجة لبية خلفية'), findsOneWidget);
    expect(find.text(ar.workcardsDoneOfRequired(1, 1)), findsOneWidget);
    // Case type 9 is not in the lookups: it is shown by number.
    expect(find.text(ar.workcardsCaseTypeFallback(9)), findsOneWidget);
    expect(find.text(ar.workcardsDoneOfRequired(0, 2)), findsOneWidget);
    final bars = tester.widgetList<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
    expect(bars.map((b) => b.value), [0.5, 2 / 3, 1.0, 0.0]);
  });

  group('a course with no required cases', () {
    for (final (locale, l10n, text) in [
      (const Locale('ar'), ar, 'لا توجد حالات مطلوبة'),
      (const Locale('en'), en, 'No cases required'),
    ]) {
      for (final (screen, location) in [
        ('list', StudentRoutes.workCards),
        ('detail', WorkCardsRoutes.detail(12)),
      ]) {
        testWidgets('test_st07_${screen}_says_so_and_does_not_look_finished_in_$locale', (
          tester,
        ) async {
          await start(
            tester,
            FakeWorkCardsRepository(
              list: [noRequirementJson()],
              detail: {...noRequirementJson(), 'cases': <Object?>[]},
            ),
            locale: locale,
            location: location,
          );

          expect(find.text(text), findsOneWidget);
          expect(find.text(l10n.workcardsCardTitle('D-501')), findsOneWidget);
          expect(find.text(l10n.workcardsDoneOfRequired(0, 0)), findsNothing);
          expect(find.byIcon(Icons.check_circle), findsNothing);
          expect(find.byType(LinearProgressIndicator), findsNothing);
        });
      }
    }

    testWidgets('test_us08_cases_done_without_a_requirement_are_counted', (tester) async {
      await start(tester, FakeWorkCardsRepository(list: [noRequirementJson(completed: 2)]));

      // The whole card and its case type.
      expect(find.text(ar.workcardsDone(2)), findsNWidgets(2));
      expect(find.text(ar.workcardsNoneRequired), findsNWidgets(2));
      expect(find.byIcon(Icons.check_circle), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('test_us08_a_reached_requirement_keeps_its_tick', (tester) async {
      await start(tester, FakeWorkCardsRepository());

      // Case type 2: 1 of 1.
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.text(ar.workcardsNoneRequired), findsNothing);
    });
  });

  testWidgets('test_st07_detail_is_titled_by_course_and_term_in_arabic_rtl', (tester) async {
    await start(tester, FakeWorkCardsRepository(), location: WorkCardsRoutes.detail(11));

    expect(Directionality.of(tester.element(find.byType(WorkCardDetailView))), TextDirection.rtl);
    expect(find.widgetWithText(AppBar, arabicTitle), findsOneWidget);
    final total = find.byKey(const ValueKey('workcard.total'));
    expect(find.descendant(of: total, matching: find.text(arabicTitle)), findsOneWidget);
    expect(
      find.descendant(of: total, matching: find.text(ar.workcardsCardTitle('E-401'))),
      findsOneWidget,
    );
  });

  testWidgets('test_st07_list_titles_are_in_english', (tester) async {
    await start(tester, FakeWorkCardsRepository(), locale: const Locale('en'));

    expect(find.text(englishTitle), findsOneWidget);
    expect(find.text(en.workcardsCardTitle('E-401')), findsOneWidget);
  });

  group('the academic year in the title', () {
    for (final (term, year) in [
      ('2026–2027 الفصل الأول (Fall)', '2026–2027'),
      ('الفصل الأول 2026–2027', '2026–2027'),
      ('الفصل الأول 2026-2027', '2026-2027'),
      ('2026-2027 Fall', '2026-2027'),
    ]) {
      test('test_nfr08_is_drawn_in_order_in "$term"', () {
        final item = WorkCardListItem.fromJson({
          'card': {...cardJson(), 'term_name': term},
          'progress': progressJson(),
        });
        final card = WorkCardSummary.from(item.card, item.progress, const {});

        expectFileNumberDrawnInOrder(card.title(ar), year);
        expectFileNumberDrawnInOrder(card.title(en), year, direction: TextDirection.ltr);
        expect(
          card.title(ar).replaceAll(RegExp('[\u2068\u2069]'), ''),
          ar.workcardsCourseTitle('مداواة لبية سريرية', term),
        );
      });
    }
  });

  testWidgets('test_us08_detail_has_no_progress_heading_without_case_types', (tester) async {
    await start(
      tester,
      FakeWorkCardsRepository(detail: {...noRequirementJson(), 'cases': <Object?>[]}),
      location: WorkCardsRoutes.detail(12),
    );

    expect(find.text(ar.workcardsProgressTitle), findsNothing);
    expect(find.text(ar.workcardsCasesTitle), findsOneWidget);
  });

  group('a card with an empty name', () {
    for (final (name, card, locale, title) in [
      (
        'the course name in the other language, for an Arabic reader',
        {...cardJson(), 'course_name_ar': ' '},
        const Locale('ar'),
        ar.workcardsCourseTitle(isolated('Clinical Endodontics'), isolated(fall)),
      ),
      (
        'the course name in the other language, for an English reader',
        {...cardJson(), 'course_name_en': ''},
        const Locale('en'),
        en.workcardsCourseTitle(isolated('مداواة لبية سريرية'), isolated(fall)),
      ),
      (
        'the course alone when the term is empty',
        {...cardJson(), 'term_name': ''},
        const Locale('ar'),
        'مداواة لبية سريرية',
      ),
    ]) {
      testWidgets('shows $name', (tester) async {
        final l10n = lookupAppLocalizations(locale);
        final repository = FakeWorkCardsRepository(
          list: [
            {'card': card, 'progress': progressJson()},
          ],
          detail: {...detailJson(), 'card': card},
        );
        await start(tester, repository, locale: locale);
        expect(find.text(title), findsOneWidget);
        expect(find.text(l10n.workcardsCardTitle('E-401')), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('workcards.card.11')));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(AppBar, title), findsOneWidget);
      });
    }

    testWidgets('shows the card number once when the course has no name', (tester) async {
      final card = {...cardJson(), 'course_name_ar': '', 'course_name_en': ''};
      final repository = FakeWorkCardsRepository(
        list: [
          {'card': card, 'progress': progressJson()},
        ],
        detail: {...detailJson(), 'card': card},
      );
      await start(tester, repository);
      expect(find.text(ar.workcardsCardTitle('E-401')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('workcards.card.11')));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, ar.workcardsCardTitle('E-401')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('workcard.total')),
          matching: find.text(ar.workcardsCardTitle('E-401')),
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('no card shows the empty state', (tester) async {
    await start(tester, FakeWorkCardsRepository(list: []));

    expect(find.byKey(const ValueKey('workcards.empty')), findsOneWidget);
    expect(find.text(ar.workcardsEmpty), findsOneWidget);
  });

  testWidgets('a failure shows the error message and retry loads again', (tester) async {
    final repository = FakeWorkCardsRepository()
      ..listFailure = const ApiError(code: ApiError.networkError);
    await start(tester, repository);

    expect(find.byKey(const ValueKey('workcards.error')), findsOneWidget);
    expect(
      find.text(const ApiError(code: ApiError.networkError).localizedMessage(ar)),
      findsOneWidget,
    );

    repository
      ..listFailure = null
      ..listAnswer = Future.value([listItemJson()]);
    await tester.tap(find.text(ar.widgetsRetry));
    await tester.pumpAndSettle();

    expect(find.text(ar.workcardsCardTitle('E-401')), findsOneWidget);
    expect(repository.listCalls, 2);
  });

  testWidgets('tapping a card opens its work card with progress, cases and grades', (tester) async {
    final repository = FakeWorkCardsRepository();
    await start(tester, repository);

    await tester.tap(find.byKey(const ValueKey('workcards.card.11')));
    await tester.pumpAndSettle();

    expect(find.byType(WorkCardDetailView), findsOneWidget);
    expect(repository.detailCalls, [11]);
    expect(find.text(ar.workcardsProgressTitle), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('workcard.type.1')),
        matching: find.text(ar.workcardsDoneOfRequired(2, 3)),
      ),
      findsOneWidget,
    );
    final doneCase = find.byKey(const ValueKey('workcard.case.21'));
    expect(
      find.descendant(of: doneCase, matching: find.text(ar.workcardsCaseCompleted)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: doneCase,
        matching: find.text(ar.workcardsGradeLine('فتح الحجرة', '8.50')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: doneCase, matching: find.text(ar.workcardsGradeLine('التحضير', 'B'))),
      findsOneWidget,
    );
  });

  testWidgets('a case without grades says so, with its status and steps approved', (tester) async {
    await start(tester, FakeWorkCardsRepository(), location: WorkCardsRoutes.detail(11));
    await tester.scrollUntilVisible(find.byKey(const ValueKey('workcard.case.22')), 200);

    final openCase = find.byKey(const ValueKey('workcard.case.22'));
    expect(
      find.descendant(of: openCase, matching: find.text(ar.workcardsCaseOpen)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: openCase, matching: find.text(ar.workcardsNoGrades)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: openCase, matching: find.textContaining(ar.workcardsStepsApproved(1, 2))),
      findsOneWidget,
    );
    expect(
      find.descendant(of: openCase, matching: find.text(ar.workcardsCaseTypeFallback(9))),
      findsOneWidget,
    );
  });

  testWidgets('the work card reads in English left to right', (tester) async {
    await start(
      tester,
      FakeWorkCardsRepository(),
      locale: const Locale('en'),
      location: WorkCardsRoutes.detail(11),
    );

    expect(Directionality.of(tester.element(find.byType(WorkCardDetailView))), TextDirection.ltr);
    expect(find.widgetWithText(AppBar, englishTitle), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('workcard.total')),
        matching: find.text(englishTitle),
      ),
      findsOneWidget,
    );
    expect(find.text(en.workcardsCardTitle('E-401')), findsOneWidget);
    expect(find.text(en.workcardsGradeLine('Access opening', '8.50')), findsOneWidget);
    expect(find.textContaining(en.workcardsTooth(11)), findsOneWidget);
  });

  testWidgets('a card that fails to load shows the error and retries', (tester) async {
    final repository = FakeWorkCardsRepository()
      ..detailFailure = const ApiError(code: 'not_found', statusCode: 404);
    await start(tester, repository, location: WorkCardsRoutes.detail(11));

    expect(find.byKey(const ValueKey('workcard.error')), findsOneWidget);

    repository
      ..detailFailure = null
      ..detailAnswer = Future.value(detailJson());
    await tester.tap(find.text(ar.widgetsRetry));
    await tester.pumpAndSettle();

    expect(find.text(ar.workcardsProgressTitle), findsOneWidget);
  });

  testWidgets('a case is tappable only when the Case screen is wired', (tester) async {
    final opened = <int>[];
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              WorkCardDetailView(cardId: 11, onOpenCase: (_, caseId) => opened.add(caseId)),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: workcardsOverrides(FakeWorkCardsRepository()),
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('workcard.case.21')));
    expect(opened, [21]);
  });
}
