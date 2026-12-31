import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/supervisor/clinic_today/view/clinic_today_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';

import '../../../shared/widgets/harness.dart';
import 'clinic_today_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  void tall(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
  }

  /// Shows the screen with a single clinic (chosen at once) unless [clinics] says otherwise.
  Future<void> show(
    WidgetTester tester,
    FakeClinicTodayRepository repository, {
    Locale locale = const Locale('ar'),
    DateTime? now,
  }) async {
    tall(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: clinicTodayOverrides(repository, now: now),
        child: harness(const ClinicTodayView(), locale: locale),
      ),
    );
    await tester.pumpAndSettle();
  }

  FakeClinicTodayRepository oneClinic() =>
      FakeClinicTodayRepository(clinics: [clinic()]);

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
      IconButton(:final onPressed) => onPressed != null,
      ButtonStyleButton(:final onPressed) => onPressed != null,
      ListTile(:final enabled) => enabled,
      _ => throw StateError('not a button: $widget'),
    };
  }

  bool selected(WidgetTester tester, String key) =>
      tester.widget<IconButton>(find.byKey(ValueKey(key))).isSelected ?? false;

  testWidgets('test_us21_five_sessions_keep_their_names_on_one_line', (tester) async {
    const names = ['الجلسة الأولى', 'الجلسة الثانية', 'الجلسة الثالثة', 'الجلسة الرابعة', 'الجلسة الخامسة'];
    await show(
      tester,
      FakeClinicTodayRepository(
        clinics: [clinic()],
        day: clinicDay(
          sessions: [
            for (final (i, name) in names.indexed)
              {
                'id': i + 1,
                'name_ar': name,
                'name_en': 'Session ${i + 1}',
                'start_time': '${8 + i}:00:00'.padLeft(8, '0'),
                'end_time': '${9 + i}:00:00'.padLeft(8, '0'),
              },
          ],
        ),
      ),
    );

    final heights = {for (final name in names) tester.getSize(find.text(name)).height};
    expect(heights, hasLength(1));
    expect(heights.single, lessThan(30));

    await tapKey(tester, 'clinicToday.session.5');
    expect(find.text(ar.clinicTodaySessionTime('12:00', '13:00')), findsOneWidget);
  });

  testWidgets('test_us21_shows_the_saved_distribution_in_arabic_rtl', (
    tester,
  ) async {
    final repository = oneClinic();
    await show(tester, repository);

    expect(
      Directionality.of(tester.element(find.byType(ClinicTodayView))),
      TextDirection.rtl,
    );
    expect(find.text(ar.clinicTodayTitle), findsOneWidget);
    expect(repository.dayLoads, [(4, testDay)]);
    // Sessions by start time, chairs by number.
    final morning = tester.getTopLeft(find.text('صباحية'));
    final afternoon = tester.getTopLeft(find.text('مسائية'));
    expect(morning.dx, greaterThan(afternoon.dx)); // right to left
    expect(
      find.text(ar.clinicTodaySessionTime('08:30', '12:30')),
      findsOneWidget,
    );
    final c1 = tester.getTopLeft(find.text('C1')).dy;
    final c2 = tester.getTopLeft(find.text('C2')).dy;
    final c3 = tester.getTopLeft(find.text('C3')).dy;
    expect(c1 < c2 && c2 < c3, isTrue);
    // The students with their saved attendance.
    expect(find.text('ليلى حداد'), findsOneWidget);
    expect(find.text('عمر نصر'), findsOneWidget);
    expect(find.text('رنا سليمان'), findsOneWidget);
    expect(find.text('END401'), findsNWidgets(2));
    expect(find.text('DIA301'), findsOneWidget);
    expect(selected(tester, 'clinicToday.present.101'), isTrue);
    expect(selected(tester, 'clinicToday.present.100'), isFalse);
    expect(selected(tester, 'clinicToday.absent.100'), isFalse);
    expect(find.text(ar.clinicTodaySave(0)), findsOneWidget);
    expect(enabled(tester, 'clinicToday.save'), isFalse);

    // The other session is one tap away; its free chair is named in one line.
    await tapKey(tester, 'clinicToday.session.2');
    expect(find.text('ليلى حداد'), findsOneWidget);
    expect(find.text('عمر نصر'), findsNothing);
    expect(find.text('END401'), findsOneWidget);
    expect(find.text(ar.clinicTodayFreeChairs('C2')), findsOneWidget);
    expect(find.byKey(const ValueKey('clinicToday.chair.13.outOfService')), findsOneWidget);
  });

  testWidgets('test_us21_out_of_service_chairs_are_disabled', (tester) async {
    await show(tester, oneClinic());

    // The chair shows its state; its student stays visible so he can be moved.
    expect(
      find.byKey(const ValueKey('clinicToday.chair.13.outOfService')),
      findsOneWidget,
    );
    expect(find.text(ar.clinicTodayOutOfService), findsOneWidget);
    expect(find.text('سامي علي'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('clinicToday.chair.11.outOfService')),
      findsNothing,
    );

    // When moving Rana, the out-of-service chair and the chair of another course are
    // disabled.
    await tapKey(tester, 'clinicToday.move.102');
    expect(find.text(ar.clinicTodayMoveTitle('رنا سليمان')), findsOneWidget);
    expect(enabled(tester, 'clinicToday.moveTo.13'), isFalse);
    expect(enabled(tester, 'clinicToday.moveTo.11'), isFalse);
    expect(
      find.text(ar.clinicTodayTargetTaken('END401 مداواة لبية')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('clinicToday.moveTo.13')));
    await tester.pumpAndSettle();
    // Nothing happens: the sheet stays open.
    expect(find.text(ar.clinicTodayMoveTitle('رنا سليمان')), findsOneWidget);
  });

  testWidgets('test_us21_bulk_attendance_sends_one_request', (tester) async {
    final repository = oneClinic();
    await show(tester, repository);

    await tapKey(tester, 'clinicToday.allPresent.1');
    await tapKey(tester, 'clinicToday.absent.102');

    expect(find.text(ar.clinicTodaySave(3)), findsOneWidget);
    expect(selected(tester, 'clinicToday.present.100'), isTrue);
    expect(selected(tester, 'clinicToday.absent.102'), isTrue);
    expect(repository.attendanceRequests, isEmpty);
    // "All present" is for the shown session only, and its marks stay while looking at another.
    await tapKey(tester, 'clinicToday.session.2');
    expect(selected(tester, 'clinicToday.present.104'), isFalse);
    expect(find.text(ar.clinicTodaySave(3)), findsOneWidget);
    await tapKey(tester, 'clinicToday.session.1');
    expect(selected(tester, 'clinicToday.absent.102'), isTrue);

    await tapKey(tester, 'clinicToday.save');

    expect(repository.attendanceRequests, hasLength(1));
    expect(
      repository.attendanceRequests.single.map(
        (m) => (m.assignmentId, m.present),
      ),
      [(100, true), (102, false), (103, true)],
    );
    expect(find.text(ar.clinicTodaySaved), findsOneWidget);
    expect(find.text(ar.clinicTodaySave(0)), findsOneWidget);
    expect(selected(tester, 'clinicToday.present.100'), isTrue);
  });

  testWidgets('test_us21_move_a_student_for_one_session', (tester) async {
    final repository = oneClinic();
    await show(tester, repository);

    await tapKey(tester, 'clinicToday.session.2');
    await tapKey(tester, 'clinicToday.move.104');
    expect(find.text(ar.clinicTodayMoveSession('مسائية')), findsOneWidget);
    expect(enabled(tester, 'clinicToday.moveTo.12'), isTrue);
    await tapKey(tester, 'clinicToday.moveTo.12');

    expect(repository.moves, [(104, 12)]);
    expect(repository.dayLoads, hasLength(2));
    expect(find.text(ar.clinicTodayMoved('C2')), findsOneWidget);
  });

  testWidgets('a refused move shows the localized message', (tester) async {
    final repository = oneClinic()
      ..error = const ApiError(code: 'chair_taken', statusCode: 409)
      ..failing = 'move';
    await show(tester, repository);

    await tapKey(tester, 'clinicToday.session.2');
    await tapKey(tester, 'clinicToday.move.104');
    await tapKey(tester, 'clinicToday.moveTo.12');

    expect(find.text(ar.apiErrorChairTaken), findsOneWidget);
  });

  testWidgets('a future day disables attendance but allows moves', (
    tester,
  ) async {
    await show(tester, oneClinic());

    await tapKey(tester, 'clinicToday.nextDay');

    expect(find.text(ar.clinicTodayFutureNotice), findsOneWidget);
    expect(enabled(tester, 'clinicToday.present.100'), isFalse);
    expect(enabled(tester, 'clinicToday.allPresent.1'), isFalse);
    expect(find.byKey(const ValueKey('clinicToday.save')), findsNothing);
    expect(enabled(tester, 'clinicToday.move.100'), isTrue);
  });

  testWidgets('a past day allows attendance but no moves', (tester) async {
    final repository = oneClinic();
    await show(tester, repository);

    await tapKey(tester, 'clinicToday.previousDay');

    expect(repository.dayLoads.last, (4, DateTime(2026, 12, 13)));
    expect(find.text(ar.clinicTodayPastNotice), findsOneWidget);
    expect(enabled(tester, 'clinicToday.present.100'), isTrue);
    expect(enabled(tester, 'clinicToday.move.100'), isFalse);
  });

  testWidgets(
    'several clinics: the first one opens at once; labs are left out',
    (tester) async {
      final repository = FakeClinicTodayRepository();
      await show(tester, repository);

      expect(find.byKey(const ValueKey('clinicToday.clinic.3')), findsNothing);
      expect(repository.dayLoads, [(4, testDay)]);
      expect(find.text('عمر نصر'), findsOneWidget);

      await tapKey(tester, 'clinicToday.clinic.9');

      expect(repository.dayLoads.last, (9, testDay));
    },
  );

  testWidgets('a clinic outside my scope shows not found with retry', (
    tester,
  ) async {
    final repository = oneClinic()
      ..error = const ApiError(code: 'not_found', statusCode: 404)
      ..failing = 'day';
    await show(tester, repository);

    expect(find.byKey(const ValueKey('clinicToday.error')), findsOneWidget);
    expect(find.text(ar.apiErrorNotFound), findsOneWidget);

    repository.error = null;
    await tester.tap(find.byType(FilledButton).first);
    await tester.pumpAndSettle();
    expect(find.text('عمر نصر'), findsOneWidget);
  });

  testWidgets('an empty day says so', (tester) async {
    await show(
      tester,
      FakeClinicTodayRepository(
        clinics: [clinic()],
        day: clinicDay(cells: []),
      ),
    );

    expect(find.text(ar.clinicTodayNoStudents), findsOneWidget);
    expect(find.byKey(const ValueKey('clinicToday.save')), findsNothing);
  });

  testWidgets('the screen works in English, left to right', (tester) async {
    await show(tester, oneClinic(), locale: const Locale('en'));

    expect(
      Directionality.of(tester.element(find.byType(ClinicTodayView))),
      TextDirection.ltr,
    );
    expect(find.text(en.clinicTodayTitle), findsOneWidget);
    expect(find.text('Morning'), findsOneWidget);
    expect(find.text('Omar Nasr'), findsOneWidget);
    expect(find.text(en.clinicTodayOutOfService), findsOneWidget);
    expect(find.textContaining(en.clinicTodayToday), findsOneWidget);
  });

  group('top bar actions (P2.8d)', () {
    Future<void> showWith(
      WidgetTester tester, {
      VoidCallback? onOpenChairsNow,
      VoidCallback? onReportFault,
      Locale locale = const Locale('ar'),
    }) async {
      tall(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: clinicTodayOverrides(oneClinic()),
          child: harness(
            ClinicTodayView(
              onOpenChairsNow: onOpenChairsNow,
              onReportFault: onReportFault,
            ),
            locale: locale,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    const chairsNow = ValueKey('clinicToday.chairsNow');
    const reportFault = ValueKey('clinicToday.reportFault');

    testWidgets('test_sv11_no_top_bar_actions_without_callbacks', (
      tester,
    ) async {
      await showWith(tester);

      expect(find.byKey(chairsNow), findsNothing);
      expect(find.byKey(reportFault), findsNothing);
    });

    testWidgets('test_sv15_chairs_now_shows_only_with_its_callback', (
      tester,
    ) async {
      var opened = 0;
      await showWith(tester, onOpenChairsNow: () => opened++);

      expect(find.byKey(chairsNow), findsOneWidget);
      expect(find.byKey(reportFault), findsNothing);
      expect(find.byTooltip(ar.chairsNowTitle), findsOneWidget);

      await tester.tap(find.byKey(chairsNow));
      expect(opened, 1);
    });

    testWidgets('test_sv13_report_fault_shows_only_with_its_callback', (
      tester,
    ) async {
      var opened = 0;
      await showWith(tester, onReportFault: () => opened++);

      expect(find.byKey(reportFault), findsOneWidget);
      expect(find.byKey(chairsNow), findsNothing);
      expect(find.byTooltip(ar.reportFaultTitle), findsOneWidget);

      await tester.tap(find.byKey(reportFault));
      expect(opened, 1);
    });

    testWidgets('both actions with their English tooltips', (tester) async {
      await showWith(
        tester,
        onOpenChairsNow: () {},
        onReportFault: () {},
        locale: const Locale('en'),
      );

      expect(find.byTooltip(en.chairsNowTitle), findsOneWidget);
      expect(find.byTooltip(en.reportFaultTitle), findsOneWidget);
    });
  });
}
