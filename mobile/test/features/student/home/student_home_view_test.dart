import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/api_error_messages.dart';
import 'package:spu_dental/features/student/home/view/student_home_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/notifications.dart';
import 'package:spu_dental/shared/widgets/widgets.dart';

import '../../../shared/text/drawn_order.dart';
import '../../../shared/widgets/harness.dart';
import 'student_home_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  Future<void> show(
    WidgetTester tester,
    FakeStudentHomeRepository repository, {
    Locale locale = const Locale('ar'),
    StudentHomeView view = const StudentHomeView(),
    Size size = const Size(1080, 4000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: studentHomeOverrides(repository),
        child: harness(view, locale: locale),
      ),
    );
    await tester.pumpAndSettle();
  }

  FakeStudentHomeRepository busy() => FakeStudentHomeRepository(
    schedule: [
      entry(),
      entry(
        assignmentId: 2,
        sessionId: 2,
        sessionNameAr: 'الجلسة الثانية',
        sessionNameEn: 'Second session',
        startTime: '10:30:00',
        endTime: '12:30:00',
        chair: '5',
      ),
    ],
    cards: [
      card(
        cases: [
          caseJson(
            id: 21,
            tooth: 36,
            steps: [
              stepJson(
                id: 2,
                status: 'returned',
                comment: 'الصورة غير واضحة',
                returnedAt: '2026-12-12T09:00:00Z',
              ),
              stepJson(
                id: 3,
                order: 2,
                status: 'submitted',
                nameAr: 'التحضير',
                nameEn: 'Shaping',
              ),
            ],
          ),
        ],
      ),
    ],
    notifications: [notification(), diagnosisReturned()],
    diagnoses: {1: diagnosis()},
    patients: {
      30: patient(id: 30, name: 'ليلى حداد', fileNo: '2026-0030'),
      51: patient(),
    },
  );

  double topOf(WidgetTester tester, String key) =>
      tester.getTopLeft(find.byKey(ValueKey(key))).dy;

  /// The texts of the session with [id] in the header: name and times, clinic, chair, course.
  void expectSession(
    int id, {
    required String name,
    required String times,
    required String clinic,
    required String chair,
  }) {
    final session = find.byKey(ValueKey('studentHome.session.$id'));
    for (final text in [times, clinic, chair]) {
      expect(find.descendant(of: session, matching: find.text(text)), findsOneWidget);
    }
    expect(
      find.descendant(of: session, matching: find.textContaining(name)),
      findsOneWidget,
    );
  }

  testWidgets('test_nfr08_file_number_in_a_notification_is_drawn_in_order', (tester) async {
    await show(
      tester,
      FakeStudentHomeRepository(
        notifications: [notification(body: 'نُقل المريض ذو الملف 2026-000013 إلى طالب آخر: سفر')],
      ),
    );

    expectFileNumberDrawnInOrderOn(tester, find.textContaining('2026-000013'), '2026-000013');
  });

  testWidgets('test_st02_shows_the_home_in_arabic_rtl', (tester) async {
    await show(tester, busy());

    expect(
      Directionality.of(tester.element(find.byType(StudentHomeView))),
      TextDirection.rtl,
    );
    expect(find.text(ar.studentHomeTitle), findsOneWidget);
    // Today: both sessions with clinic and chair.
    expect(find.text(ar.studentHomeToday), findsOneWidget);
    expectSession(
      1,
      name: 'الجلسة الأولى',
      times: '08:00–10:00',
      clinic: '2 عيادة التشخيص',
      chair: '3',
    );
    expectSession(
      2,
      name: 'الجلسة الثانية',
      times: '10:30–12:30',
      clinic: '2 عيادة التشخيص',
      chair: '5',
    );
    // Returned to fix: the diagnosis and the step, with their comments.
    expect(find.text(ar.studentHomeReturned), findsOneWidget);
    expect(find.text(ar.studentHomeDiagnosis), findsOneWidget);
    expect(
      find.text(ar.studentHomeComment('أكمل السوابق المرضية')),
      findsOneWidget,
    );
    expect(find.text(ar.studentHomeStep(1, 'فتح الحجرة')), findsOneWidget);
    expect(
      find.text(ar.studentHomeComment('الصورة غير واضحة')),
      findsOneWidget,
    );
    expect(
      find.text(ar.studentHomePatient('ليلى حداد', '2026-0030')),
      findsNWidgets(2),
    );
    expect(find.text('36'), findsNWidgets(2));
    expect(
      find.bySemanticsLabel(RegExp(ar.studentHomeTooth(36))),
      findsWidgets,
    );
    // Waiting for approval.
    expect(find.text(ar.studentHomeWaiting), findsOneWidget);
    expect(find.text(ar.studentHomeStep(2, 'التحضير')), findsOneWidget);
    // Latest notifications.
    expect(find.text(ar.studentHomeNotifications), findsOneWidget);
    expect(find.text('تمت الموافقة على الخطوة'), findsOneWidget);
    expect(find.text('أُعيد التشخيص'), findsOneWidget);
  });

  testWidgets('test_st02_returned_items_come_first_under_todays_session', (tester) async {
    await show(tester, busy());

    final returned = topOf(tester, 'studentHome.returned');
    expect(topOf(tester, 'studentHome.today'), lessThan(returned));
    expect(returned, lessThan(topOf(tester, 'studentHome.waiting')));
    expect(returned, lessThan(topOf(tester, 'studentHome.notifications')));
    expect(
      topOf(tester, 'studentHome.returned.diagnosis.1'),
      lessThan(topOf(tester, 'studentHome.returned.step.2')),
    );
  });

  testWidgets('test_st02_no_clinic_today', (tester) async {
    await show(
      tester,
      FakeStudentHomeRepository(notifications: [notification()]),
    );

    expect(find.text(ar.studentHomeNoClinicToday), findsOneWidget);
    expect(find.byKey(const ValueKey('studentHome.returned')), findsNothing);
    expect(find.byKey(const ValueKey('studentHome.waiting')), findsNothing);
  });

  testWidgets('test_st02_english_ltr', (tester) async {
    await show(tester, busy(), locale: const Locale('en'));

    expect(
      Directionality.of(tester.element(find.byType(StudentHomeView))),
      TextDirection.ltr,
    );
    expect(find.text(en.studentHomeReturned), findsOneWidget);
    expect(find.text(en.studentHomeStep(1, 'Access opening')), findsOneWidget);
    expectSession(
      1,
      name: 'First session',
      times: '08:00–10:00',
      clinic: '2 Diagnosis clinic',
      chair: '3',
    );
  });

  testWidgets('test_st02_each_row_calls_its_callback', (tester) async {
    final opened = <String>[];
    await show(
      tester,
      busy(),
      view: StudentHomeView(
        onOpenDiagnosis: (id) => opened.add('diagnosis:$id'),
        onOpenCase: (id) => opened.add('case:$id'),
        onOpenSchedule: () => opened.add('schedule'),
        onOpenNotification: (AppNotification n) =>
            opened.add('notification:${n.id}'),
        onOpenNotifications: () => opened.add('notifications'),
      ),
    );

    await tester.tap(
      find.byKey(const ValueKey('studentHome.returned.diagnosis.1')),
    );
    await tester.tap(find.byKey(const ValueKey('studentHome.returned.step.2')));
    await tester.tap(find.byKey(const ValueKey('studentHome.waiting.step.3')));
    await tester.tap(find.byKey(const ValueKey('studentHome.schedule')));
    await tester.tap(find.byKey(const ValueKey('studentHome.notification.9')));
    await tester.tap(
      find.byKey(const ValueKey('studentHome.allNotifications')),
    );

    expect(opened, [
      'diagnosis:1',
      'case:21',
      'case:21',
      'schedule',
      'notification:9',
      'notifications',
    ]);
  });

  testWidgets('the button of a returned item opens it', (tester) async {
    final opened = <String>[];
    await show(
      tester,
      busy(),
      view: StudentHomeView(
        onOpenDiagnosis: (id) => opened.add('diagnosis:$id'),
        onOpenCase: (id) => opened.add('case:$id'),
      ),
    );

    await tester.tap(find.text(ar.studentHomeFixDiagnosis));
    await tester.tap(find.text(ar.studentHomeFixStep));

    expect(opened, ['diagnosis:1', 'case:21']);
  });

  testWidgets('nothing overflows on a narrow phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await show(tester, busy(), size: const Size(720, 6000));

    expect(tester.takeException(), isNull);
  });

  testWidgets('test_st02_loading', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: studentHomeOverrides(busy()),
        child: harness(const StudentHomeView()),
      ),
    );

    expect(find.byType(LoadingState), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('test_st02_empty_state', (tester) async {
    await show(tester, FakeStudentHomeRepository());

    expect(find.byKey(const ValueKey('studentHome.empty')), findsOneWidget);
    expect(find.text(ar.studentHomeEmpty), findsOneWidget);
  });

  testWidgets('test_st02_error_with_localized_message_and_retry', (
    tester,
  ) async {
    final repository = busy()
      ..error = const ApiError(code: 'network_error', message: 'offline');
    await show(tester, repository);

    expect(find.byKey(const ValueKey('studentHome.error')), findsOneWidget);
    expect(
      find.text(
        const ApiError(code: 'network_error', message: '').localizedMessage(ar),
      ),
      findsOneWidget,
    );

    repository.error = null;
    await tester.tap(find.text(ar.widgetsRetry));
    await tester.pumpAndSettle();

    expect(find.text(ar.studentHomeReturned), findsOneWidget);
    expect(repository.loads, 2);
  });

  group('coming back to the home', () {
    late ValueNotifier<bool> shown;

    /// The home as a tab of the shell holds it: kept alive, its tickers off while hidden.
    Future<void> showTab(
      WidgetTester tester,
      FakeStudentHomeRepository repository,
    ) async {
      shown = ValueNotifier(true);
      addTearDown(shown.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: studentHomeOverrides(repository),
          child: harness(
            ValueListenableBuilder(
              valueListenable: shown,
              builder: (_, shown, _) => Offstage(
                offstage: !shown,
                child: TickerMode(
                  enabled: shown,
                  child: const StudentHomeView(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> leaveAndReturn(WidgetTester tester) async {
      shown.value = false;
      await tester.pumpAndSettle();
      shown.value = true;
    }

    testWidgets('test_st02_loads_once_on_opening_and_once_per_return', (
      tester,
    ) async {
      final repository = busy();
      await showTab(tester, repository);
      expect(repository.loads, 1);

      // Built again while it stays on screen.
      tester.element(find.byType(StudentHomeView)).markNeedsBuild();
      await tester.pumpAndSettle();
      expect(repository.loads, 1);

      for (final loads in [2, 3]) {
        await leaveAndReturn(tester);
        await tester.pumpAndSettle();
        expect(repository.loads, loads);
      }
    });

    testWidgets('test_st02_what_was_loaded_stays_while_it_loads_again', (
      tester,
    ) async {
      final repository = busy();
      await showTab(tester, repository);

      final gate = repository.gate = Completer<void>();
      await leaveAndReturn(tester);
      await tester.pump();
      await tester.pump();

      expect(repository.loads, 2);
      expect(find.byType(LoadingState), findsNothing);
      expect(find.text(ar.studentHomeReturned), findsOneWidget);

      repository
        ..cards = []
        ..diagnoses = {};
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text(ar.studentHomeReturned), findsNothing);
    });

    testWidgets('test_st02_a_failed_refresh_shows_the_error_with_retry', (
      tester,
    ) async {
      final repository = busy();
      await showTab(tester, repository);

      repository.error = const ApiError(
        code: 'network_error',
        message: 'offline',
      );
      await leaveAndReturn(tester);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('studentHome.error')), findsOneWidget);
      expect(find.text(ar.studentHomeReturned), findsNothing);

      repository.error = null;
      await tester.tap(find.text(ar.widgetsRetry));
      await tester.pumpAndSettle();
      expect(find.text(ar.studentHomeReturned), findsOneWidget);
    });
  });
}
