import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/supervisor/chairs_now/model/chair_board.dart';
import 'package:spu_dental/features/supervisor/chairs_now/view/chair_state_style.dart';
import 'package:spu_dental/features/supervisor/chairs_now/view/chairs_now_view.dart';
import 'package:spu_dental/features/supervisor/chairs_now/view/seat_students_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/scheduling.dart';

import '../../../shared/widgets/harness.dart';
import 'chairs_now_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  void tall(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
  }

  /// Shows the screen with a single clinic (chosen at once) unless the fake says otherwise.
  Future<void> show(
    WidgetTester tester,
    FakeChairsNowRepository repository, {
    Locale locale = const Locale('ar'),
    Duration? refreshEvery,
  }) async {
    tall(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: chairsNowOverrides(repository, refreshEvery: refreshEvery),
        child: harness(const ChairsNowView(), locale: locale),
      ),
    );
    await tester.pumpAndSettle();
  }

  FakeChairsNowRepository oneClinic({ClinicNow Function()? now}) =>
      FakeChairsNowRepository(clinics: [clinic()], now: now?.call());

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(ValueKey(key));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String key) {
    final widget = tester.widget(find.byKey(ValueKey(key)));
    return switch (widget) {
      ButtonStyleButton(:final onPressed) => onPressed != null,
      FloatingActionButton(:final onPressed) => onPressed != null,
      ListTile(:final enabled) => enabled,
      CheckboxListTile(:final onChanged) => onChanged != null,
      _ => throw StateError('not a button: $widget'),
    };
  }

  String time(String locale, String iso) =>
      clockTime(locale, DateTime.parse(iso));

  testWidgets('test_us26_shows_the_chair_table_in_arabic_rtl', (tester) async {
    final repository = oneClinic();
    await show(tester, repository);

    expect(
      Directionality.of(tester.element(find.byType(ChairsNowView))),
      TextDirection.rtl,
    );
    expect(find.text(ar.chairsNowTitle), findsOneWidget);
    expect(find.text(ar.chairsNowSession('صباحية')), findsOneWidget);
    expect(repository.nowLoads, [4]);
    // Chairs by number, each with its state in words and an icon.
    final ys = [
      for (final id in [11, 12, 13, 14])
        tester.getTopLeft(find.byKey(ValueKey('chairsNow.chair.$id'))).dy,
    ];
    expect(ys, [...ys]..sort());
    expect(
      find.byKey(const ValueKey('chairsNow.state.11.available')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('chairsNow.state.12.busy')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('chairsNow.state.13.outOfService')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('chairsNow.state.14.reserved')),
      findsOneWidget,
    );
    expect(find.text(ar.chairsNowStateBusy), findsWidgets);
    expect(find.text(ar.chairsNowStateOutOfService), findsWidgets);
    // The students and since when; the fault of the out-of-service chair.
    expect(find.text('ليلى حداد · عمر نصر'), findsOneWidget);
    expect(
      find.text(ar.chairsNowSince(time('ar', seatedAtJson), 'د. سامر')),
      findsOneWidget,
    );
    expect(find.text('تسرب ماء'), findsOneWidget);
    expect(
      find.text(ar.chairsNowUpdated(clockTime('ar', testNow))),
      findsOneWidget,
    );
    // Free on the busy chair, seat on the free ones.
    expect(find.byKey(const ValueKey('chairsNow.free.12')), findsOneWidget);
    expect(find.byKey(const ValueKey('chairsNow.seatHere.11')), findsOneWidget);
    expect(find.byKey(const ValueKey('chairsNow.seatHere.14')), findsOneWidget);
    expect(find.byKey(const ValueKey('chairsNow.seatHere.12')), findsNothing);
    expect(find.byKey(const ValueKey('chairsNow.seatHere.13')), findsNothing);
  });

  testWidgets('shows the table in English, left to right', (tester) async {
    await show(tester, oneClinic(), locale: const Locale('en'));

    expect(
      Directionality.of(tester.element(find.byType(ChairsNowView))),
      TextDirection.ltr,
    );
    expect(find.text(en.chairsNowTitle), findsOneWidget);
    expect(find.text('Layla Haddad · Omar Nasr'), findsOneWidget);
    expect(find.text('Water leak'), findsOneWidget);
  });

  testWidgets('several clinics: the first one opens at once', (tester) async {
    final repository = FakeChairsNowRepository();
    await show(tester, repository);

    expect(repository.nowLoads, [4]);
    expect(find.byKey(const ValueKey('chairsNow.chair.12')), findsOneWidget);
    await tapKey(tester, 'chairsNow.clinic.9');
    expect(repository.nowLoads.last, 9);
  });

  testWidgets('test_us26_refreshes_every_15_seconds_while_open', (
    tester,
  ) async {
    final repository = oneClinic();
    await show(tester, repository, refreshEvery: const Duration(seconds: 15));
    expect(repository.nowLoads, [4]);

    repository.nowValue = clinicNowFreed();
    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();

    expect(repository.nowLoads, [4, 4]);
    expect(find.byKey(const ValueKey('chairsNow.free.12')), findsNothing);
    expect(
      find.byKey(const ValueKey('chairsNow.state.12.available')),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 15));
    expect(repository.nowLoads, [4, 4, 4]);

    // Closing the screen stops the refresh.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
    expect(repository.nowLoads, hasLength(3));
  });

  testWidgets('pull to refresh loads the table again', (tester) async {
    final repository = oneClinic();
    await show(tester, repository);

    await tester.fling(
      find.byKey(const ValueKey('chairsNow.chair.11')),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();

    expect(repository.nowLoads, [4, 4]);
  });

  testWidgets('a failed refresh keeps the table and warns', (tester) async {
    final repository = oneClinic();
    await show(tester, repository, refreshEvery: const Duration(seconds: 15));

    repository.error = const ApiError(code: 'network_error');
    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('chairsNow.refreshFailed')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('chairsNow.chair.12')), findsOneWidget);
  });

  testWidgets('a failed load shows the error and retries', (tester) async {
    final repository = oneClinic()
      ..failing = 'now'
      ..error = const ApiError(code: 'not_found', statusCode: 404);
    await show(tester, repository);

    expect(find.byKey(const ValueKey('chairsNow.error')), findsOneWidget);
    expect(find.text(ar.apiErrorNotFound), findsOneWidget);

    repository.error = null;
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chairsNow.chair.12')), findsOneWidget);
  });

  testWidgets('test_us26_seat_students_at_a_free_chair', (tester) async {
    final repository = oneClinic()
      ..afterSeat = clinicNow(
        chairs: [
          chairNowJson(
            state: 'busy',
            students: [
              boardStudentJson(id: 20, nameAr: 'رنا سليمان'),
              boardStudentJson(id: 21, nameAr: 'سامي علي'),
            ],
            seatedAt: seatedAtJson,
          ),
        ],
      );
    await show(tester, repository);

    await tapKey(tester, 'chairsNow.seat');
    expect(find.byType(SeatStudentsView), findsOneWidget);
    expect(repository.searches, [(4, null)]);
    // Rana is planned for C4; Layla sits at C2 and cannot be chosen.
    expect(find.text(ar.chairsNowPlannedFor('C4')), findsOneWidget);
    expect(find.text(ar.chairsNowSeatedAt('C2')), findsOneWidget);
    expect(enabled(tester, 'chairsNow.student.7'), isFalse);
    expect(enabled(tester, 'chairsNow.chooseChair'), isFalse);

    await tapKey(tester, 'chairsNow.student.20');
    await tapKey(tester, 'chairsNow.student.21');
    expect(enabled(tester, 'chairsNow.chooseChair'), isTrue);

    await tapKey(tester, 'chairsNow.chooseChair');
    // Only the free chairs can be picked.
    expect(enabled(tester, 'chairsNow.pick.11'), isTrue);
    expect(enabled(tester, 'chairsNow.pick.14'), isTrue);
    expect(enabled(tester, 'chairsNow.pick.12'), isFalse);
    expect(enabled(tester, 'chairsNow.pick.13'), isFalse);

    await tapKey(tester, 'chairsNow.pick.11');

    expect(repository.seats.single.$1, 11);
    expect(repository.seats.single.$2, [20, 21]);
    expect(repository.nowLoads, [4, 4]);
    expect(find.byType(SeatStudentsView), findsNothing);
    expect(find.text(ar.chairsNowSeated('C1')), findsOneWidget);
    expect(find.byKey(const ValueKey('chairsNow.free.11')), findsOneWidget);
  });

  testWidgets('seat here: the chair is chosen already', (tester) async {
    final repository = oneClinic();
    await show(tester, repository);

    await tapKey(tester, 'chairsNow.seatHere.14');
    expect(find.text(ar.chairsNowSeatTitleAt('C4')), findsOneWidget);
    expect(find.byKey(const ValueKey('chairsNow.chooseChair')), findsNothing);
    expect(enabled(tester, 'chairsNow.seatAt'), isFalse);

    await tapKey(tester, 'chairsNow.student.20');
    await tapKey(tester, 'chairsNow.seatAt');

    expect(repository.seats.single.$1, 14);
    expect(repository.seats.single.$2, [20]);
    expect(find.byType(SeatStudentsView), findsNothing);
  });

  testWidgets('test_us26_one_to_three_students_enforced', (tester) async {
    final repository = oneClinic();
    await show(tester, repository);
    await tapKey(tester, 'chairsNow.seat');

    for (final id in [20, 21, 22]) {
      await tapKey(tester, 'chairsNow.student.$id');
    }
    await tapKey(tester, 'chairsNow.student.23');

    expect(find.text(ar.chairsNowAtMostThree), findsOneWidget);
    final checks = tester.widgetList<CheckboxListTile>(
      find.byType(CheckboxListTile),
    );
    expect(checks.where((c) => c.value ?? false), hasLength(3));
    expect(find.text(ar.chairsNowSelectedCount(3)), findsOneWidget);
  });

  testWidgets(
    'test_br15_warns_about_the_course_and_the_number_and_still_seats',
    (tester) async {
      final repository = oneClinic()
        ..studentList = [
          seatable(studentsPerChair: 1),
          seatable(id: 21, nameAr: 'سامي علي', studentsPerChair: 2),
          seatable(id: 22, nameAr: 'هالة خوري', inClinicCourse: false),
        ];
      await show(tester, repository);
      await tapKey(tester, 'chairsNow.seatHere.14');

      await tapKey(tester, 'chairsNow.student.20');
      expect(find.byKey(const ValueKey('chairsNow.limitPassed')), findsNothing);

      await tapKey(tester, 'chairsNow.student.21');
      expect(find.text(ar.chairsNowLimitPassed(1)), findsOneWidget);
      expect(find.text(ar.chairsNowNotEnrolled('هالة خوري')), findsNothing);

      await tapKey(tester, 'chairsNow.student.20');
      expect(find.byKey(const ValueKey('chairsNow.limitPassed')), findsNothing);

      await tapKey(tester, 'chairsNow.student.22');
      expect(find.text(ar.chairsNowNotEnrolled('هالة خوري')), findsOneWidget);

      await tapKey(tester, 'chairsNow.seatAt');
      expect(repository.seats.single.$2, [21, 22]);
    },
  );

  testWidgets('search sends the text and keeps the chosen students', (
    tester,
  ) async {
    final repository = oneClinic();
    await show(tester, repository);
    await tapKey(tester, 'chairsNow.seat');
    await tapKey(tester, 'chairsNow.student.20');

    await tester.enterText(
      find.byKey(const ValueKey('chairsNow.search')),
      'Sami',
    );
    await tester.pumpAndSettle();

    expect(repository.searches.last, (4, 'Sami'));
    expect(find.byKey(const ValueKey('chairsNow.student.22')), findsNothing);
    expect(find.text(ar.chairsNowSelectedCount(1)), findsOneWidget);
  });

  testWidgets('test_us26_chair_busy_shows_its_message_and_reloads', (
    tester,
  ) async {
    final repository = oneClinic()
      ..failing = 'seat'
      ..error = const ApiError(code: 'chair_busy', statusCode: 409)
      ..afterSeat = clinicNow(
        chairs: [
          chairNowJson(
            state: 'busy',
            students: [boardStudentJson(id: 30, nameAr: 'باسل')],
            seatedAt: seatedAtJson,
          ),
          chairNowJson(id: 14, number: 4, state: 'reserved'),
        ],
      );
    await show(tester, repository);
    await tapKey(tester, 'chairsNow.seat');
    await tapKey(tester, 'chairsNow.student.20');
    await tapKey(tester, 'chairsNow.chooseChair');

    await tapKey(tester, 'chairsNow.pick.11');

    expect(repository.seats, hasLength(1));
    expect(find.text(ar.apiErrorChairBusy), findsOneWidget);
    expect(repository.nowLoads, [4, 4]);
    // The page stays open with the students chosen; C1 is busy now.
    expect(find.byType(SeatStudentsView), findsOneWidget);
    expect(find.text(ar.chairsNowSelectedCount(1)), findsOneWidget);
    // Once the message is gone, the chair picker shows C1 busy.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapKey(tester, 'chairsNow.chooseChair');
    expect(enabled(tester, 'chairsNow.pick.11'), isFalse);
    expect(enabled(tester, 'chairsNow.pick.14'), isTrue);
  });

  testWidgets('student_already_seated reloads the students too', (
    tester,
  ) async {
    final repository = oneClinic()
      ..failing = 'seat'
      ..error = const ApiError(code: 'student_already_seated', statusCode: 409);
    await show(tester, repository);
    await tapKey(tester, 'chairsNow.seat');
    await tapKey(tester, 'chairsNow.student.20');
    await tapKey(tester, 'chairsNow.chooseChair');

    repository.studentList = [
      seatable(chairId: 14),
      ...seatableStudentList().skip(1),
    ];
    await tapKey(tester, 'chairsNow.pick.11');

    expect(find.text(ar.apiErrorStudentAlreadySeated), findsOneWidget);
    expect(repository.searches, hasLength(2));
    expect(enabled(tester, 'chairsNow.student.20'), isFalse);
    expect(find.text(ar.chairsNowSelectedCount(0)), findsOneWidget);
  });

  testWidgets('test_us26_free_a_busy_chair', (tester) async {
    final repository = oneClinic()..afterFree = clinicNowFreed();
    await show(tester, repository);

    await tapKey(tester, 'chairsNow.free.12');
    expect(find.text(ar.chairsNowFreeTitle('C2')), findsOneWidget);
    await tester.tap(find.text(ar.chairsNowFreeConfirm));
    await tester.pumpAndSettle();

    expect(repository.frees, [12]);
    expect(repository.nowLoads, [4, 4]);
    expect(find.text(ar.chairsNowFreed('C2')), findsOneWidget);
    expect(find.byKey(const ValueKey('chairsNow.free.12')), findsNothing);
  });

  testWidgets('cancelling the free dialog sends nothing', (tester) async {
    final repository = oneClinic();
    await show(tester, repository);

    await tapKey(tester, 'chairsNow.free.12');
    await tester.tap(find.text(ar.widgetsCancel));
    await tester.pumpAndSettle();

    expect(repository.frees, isEmpty);
  });

  testWidgets('a closed clinic: no seating, a notice', (tester) async {
    await show(tester, oneClinic(now: () => clinicNow(closed: true)));

    expect(find.byKey(const ValueKey('chairsNow.closed')), findsOneWidget);
    expect(find.text(ar.chairsNowClosed), findsOneWidget);
    expect(enabled(tester, 'chairsNow.seat'), isFalse);
    expect(find.byKey(const ValueKey('chairsNow.seatHere.11')), findsNothing);
    expect(
      find.byKey(const ValueKey('chairsNow.state.11.closed')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('chairsNow.state.13.outOfService')),
      findsOneWidget,
    );
  });

  test('every chair state has its own colour tone and icon', () {
    final tones = {for (final s in ChairShown.values) s.tone};
    final icons = {for (final s in ChairShown.values) s.icon};
    expect(tones, hasLength(ChairShown.values.length));
    expect(icons, hasLength(ChairShown.values.length));
  });
}
