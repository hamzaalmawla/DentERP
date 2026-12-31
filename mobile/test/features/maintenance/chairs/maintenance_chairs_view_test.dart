import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/maintenance/chairs/view/chair_detail_view.dart';
import 'package:spu_dental/features/maintenance/chairs/view/maintenance_clinics_view.dart';
import 'package:spu_dental/features/maintenance/tickets/view/ticket_detail_view.dart';
import 'package:spu_dental/features/maintenance/tickets/viewmodel/maintenance_tickets_providers.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../../shared/widgets/harness.dart';
import '../tickets/maintenance_tickets_fixtures.dart' as tickets;
import 'maintenance_chairs_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  void tall(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
  }

  Future<void> show(
    WidgetTester tester,
    Widget screen,
    FakeMaintenanceChairsRepository repository, {
    Locale locale = const Locale('ar'),
  }) async {
    tall(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: maintenanceChairsOverrides(repository),
        child: harness(screen, locale: locale),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(ValueKey(key));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String key) =>
      tester.widget<ButtonStyleButton>(find.byKey(ValueKey(key))).onPressed !=
      null;

  group('MaintenanceClinicsView', () {
    testWidgets('test_us18_round_button_shows_only_with_its_callback', (
      tester,
    ) async {
      const round = ValueKey('mtChairs.round');
      await show(
        tester,
        const MaintenanceClinicsView(),
        FakeMaintenanceChairsRepository(),
      );
      expect(find.byKey(round), findsNothing);

      var opened = 0;
      await show(
        tester,
        MaintenanceClinicsView(onOpenRound: () => opened++),
        FakeMaintenanceChairsRepository(),
      );
      expect(find.text(ar.mtRoundTitle), findsOneWidget);
      await tester.tap(find.byKey(round));
      expect(opened, 1);
    });

    testWidgets('test_mt02_shows_clinics_and_tickets_by_age_in_arabic_rtl', (
      tester,
    ) async {
      await show(
        tester,
        const MaintenanceClinicsView(),
        FakeMaintenanceChairsRepository(),
      );

      expect(
        Directionality.of(tester.element(find.byType(MaintenanceClinicsView))),
        TextDirection.rtl,
      );
      // The header, until the name of the user is known, and over the clinics.
      expect(find.text(ar.mtChairsTitle), findsNWidgets(2));
      expect(find.text(ar.mtChairsOpenTickets(4)), findsOneWidget);
      for (final age in ['today', 'days1To2', 'days3To6', 'week']) {
        expect(find.byKey(ValueKey('mtChairs.age.$age')), findsOneWidget);
      }
      expect(find.text(ar.mtChairsAgeWeek), findsOneWidget);
      // Clinic 2 then clinic 10; the lab is left out.
      expect(find.text(ar.mtChairsClinicLabel('2', 'عيادة اللبية')), findsOne);
      expect(
        find.text(ar.mtChairsClinicLabel('10', 'عيادة التشخيص')),
        findsOne,
      );
      expect(find.text(ar.mtChairsClinicLabel('1', 'المخبر')), findsNothing);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('mtChairs.clinic.4'))).dy,
        lessThan(
          tester.getTopLeft(find.byKey(const ValueKey('mtChairs.clinic.9'))).dy,
        ),
      );
      expect(find.text(ar.mtChairsInService(2)), findsOneWidget);
      expect(find.text(ar.mtChairsOutOfService(1)), findsOneWidget);
      expect(find.text(ar.mtChairsOpenTickets(3)), findsOneWidget);
      expect(
        find.text(ar.mtChairsOldestTicket(ar.mtChairsAgeDays(8))),
        findsOneWidget,
      );
    });

    testWidgets('test_mt02_a_clinic_opens_to_its_chairs_with_their_status', (
      tester,
    ) async {
      await show(
        tester,
        const MaintenanceClinicsView(),
        FakeMaintenanceChairsRepository(),
        locale: const Locale('en'),
      );
      expect(find.byKey(const ValueKey('mtChairs.chair.13')), findsNothing);

      await tapKey(tester, 'mtChairs.clinicTile.4');

      final rows = [
        for (final id in [11, 12, 13])
          tester.getTopLeft(find.byKey(ValueKey('mtChairs.chair.$id'))).dy,
      ];
      expect(rows, orderedEquals([...rows]..sort()));
      final chair3 = find.byKey(const ValueKey('mtChairs.chair.13'));
      expect(
        find.descendant(of: chair3, matching: find.text(en.mtChairsStatusOut)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: chair3,
          matching: find.text(en.mtChairsOpenTickets(2)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a chair opens its detail', (tester) async {
      final repository = FakeMaintenanceChairsRepository();
      await show(tester, const MaintenanceClinicsView(), repository);

      await tapKey(tester, 'mtChairs.clinicTile.4');
      await tapKey(tester, 'mtChairs.chair.13');

      expect(find.byType(ChairDetailView), findsOneWidget);
      expect(find.text(ar.mtChairsChairLabel(3)), findsWidgets);
      expect(repository.historyLoads, [13]);
    });

    testWidgets('a failure shows the API message and retries', (tester) async {
      final repository = FakeMaintenanceChairsRepository()
        ..error = const ApiError(code: 'permission_denied');
      await show(tester, const MaintenanceClinicsView(), repository);

      expect(find.byKey(const ValueKey('mtChairs.error')), findsOneWidget);

      repository.error = null;
      await tester.tap(find.byType(FilledButton).first);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('mtChairs.clinic.4')), findsOneWidget);
    });

    testWidgets('no clinic shows the empty message', (tester) async {
      await show(
        tester,
        const MaintenanceClinicsView(),
        FakeMaintenanceChairsRepository(clinics: const [], tickets: const []),
      );

      expect(find.text(ar.mtChairsClinicsEmpty), findsOneWidget);
      expect(find.text(ar.mtChairsOpenTickets(0)), findsOneWidget);
    });
  });

  group('ChairDetailView', () {
    const detail = ChairDetailView(chairId: 13, chairNumber: 3);

    testWidgets('test_mt08_shows_status_tickets_and_rounds_in_arabic_rtl', (
      tester,
    ) async {
      await show(tester, detail, FakeMaintenanceChairsRepository());

      expect(
        Directionality.of(tester.element(find.byType(ChairDetailView))),
        TextDirection.rtl,
      );
      expect(find.text(ar.mtChairsChairLabel(3)), findsOneWidget);
      expect(find.text(ar.mtChairsStatusOut), findsOneWidget);
      // The open leak first, then the resolved light, each with its moves.
      final leak = find.byKey(const ValueKey('mtChair.ticket.70'));
      final light = find.byKey(const ValueKey('mtChair.ticket.60'));
      expect(tester.getTopLeft(leak).dy, lessThan(tester.getTopLeft(light).dy));
      expect(
        find.descendant(
          of: leak,
          matching: find.text(ar.mtChairsTicketTitle(70, 'تسرب ماء')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: leak, matching: find.text(ar.mtChairsBlocksChair)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: light,
          matching: find.text(ar.mtChairsTicketResolution('تم تبديل المصباح')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: light,
          matching: find.text(ar.mtChairsTicketResolved),
        ),
        findsWidgets,
      );
      // Rounds, newest first: the afternoon one found the leak.
      final afternoon = find.byKey(const ValueKey('mtChair.round.41'));
      final morning = find.byKey(const ValueKey('mtChair.round.40'));
      final late = find.text(ar.mtChairsRoundLate);
      expect(find.descendant(of: afternoon, matching: late), findsOneWidget);
      expect(find.descendant(of: morning, matching: late), findsNothing);
      expect(
        tester.getTopLeft(afternoon).dy,
        lessThan(tester.getTopLeft(morning).dy),
      );
      expect(
        find.descendant(
          of: afternoon,
          matching: find.text(
            ar.mtChairsCheckFailed('الماء', 'تسرب تحت الكرسي'),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: morning,
          matching: find.text(ar.mtChairsRoundAllOk),
        ),
        findsOneWidget,
      );
    });

    testWidgets('test_mt08_a_ticket_opens_with_its_history', (tester) async {
      final repository = FakeMaintenanceChairsRepository();
      final ticketRepository = tickets.FakeTicketsRepository();
      tall(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...maintenanceChairsOverrides(repository),
            maintenanceTicketsRepositoryProvider.overrideWithValue(ticketRepository),
            ticketPhotosProvider.overrideWithValue(tickets.FakeTicketPhotos()),
          ],
          child: harness(detail),
        ),
      );
      await tester.pumpAndSettle();
      final loads = repository.historyLoads.length;

      await tapKey(tester, 'mtChair.ticket.70');

      expect(find.byType(TicketDetailView), findsOneWidget);
      expect(find.byKey(const ValueKey('mtTicket.history')), findsOneWidget);
      expect(find.byKey(const ValueKey('mtTicket.event.0')), findsOneWidget);

      // Back on the chair, which loads again: the repair can change its status.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(TicketDetailView), findsNothing);
      expect(repository.historyLoads.length, greaterThan(loads));
    });

    testWidgets('test_mt06_a_blocking_ticket_disables_put_back', (
      tester,
    ) async {
      await show(tester, detail, FakeMaintenanceChairsRepository());

      expect(find.text(ar.mtChairsBlocked(70)), findsOneWidget);
      expect(find.text(ar.mtChairsPutBack), findsOneWidget);
      expect(enabled(tester, 'mtChair.change'), isFalse);
    });

    testWidgets('test_mt07_status_change_needs_a_reason', (tester) async {
      final repository = FakeMaintenanceChairsRepository(
        chairHistory: quietHistory(),
      );
      await show(tester, detail, repository, locale: const Locale('en'));

      expect(find.text(en.mtChairsNoTickets), findsOneWidget);
      expect(find.text(en.mtChairsNoRounds), findsOneWidget);
      await tapKey(tester, 'mtChair.change');
      expect(find.text(en.mtChairsTakeOut), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('mtChair.save')));
      await tester.pumpAndSettle();

      // The dialog stays open and says the reason is required; nothing is sent.
      expect(find.text(en.mtChairsReasonRequired), findsOneWidget);
      expect(find.byKey(const ValueKey('mtChair.reason')), findsOneWidget);
      expect(repository.statusChanges, isEmpty);

      await tester.enterText(
        find.byKey(const ValueKey('mtChair.reason')),
        'Yearly service',
      );
      await tester.pump();
      expect(find.text(en.mtChairsReasonRequired), findsNothing);
      await tester.tap(find.byKey(const ValueKey('mtChair.save')));
      await tester.pumpAndSettle();

      expect(repository.statusChanges.single, (
        13,
        ChairStatus.outOfService,
        'Yearly service',
      ));
      expect(find.text(en.mtChairsNowOutOfService(3)), findsOneWidget);
      expect(find.text(en.mtChairsStatusOut), findsOneWidget);
      expect(find.text(en.mtChairsPutBack), findsOneWidget);
    });

    testWidgets('cancel sends nothing', (tester) async {
      final repository = FakeMaintenanceChairsRepository(
        chairHistory: quietHistory(),
      );
      await show(tester, detail, repository);

      await tapKey(tester, 'mtChair.change');
      await tester.enterText(
        find.byKey(const ValueKey('mtChair.reason')),
        'صيانة',
      );
      await tester.tap(find.byKey(const ValueKey('mtChair.cancel')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('mtChair.reason')), findsNothing);
      expect(repository.statusChanges, isEmpty);
      expect(find.text(ar.mtChairsStatusIn), findsOneWidget);
    });

    testWidgets('test_mt07_puts_a_chair_back_and_shows_a_refusal', (
      tester,
    ) async {
      final repository =
          FakeMaintenanceChairsRepository(
              chairHistory: quietHistory(status: 'out_of_service'),
            )
            ..error = const ApiError(code: 'chair_has_blocking_ticket')
            ..failing = 'status';
      await show(tester, detail, repository);

      await tapKey(tester, 'mtChair.change');
      await tester.enterText(
        find.byKey(const ValueKey('mtChair.reason')),
        'تم الإصلاح',
      );
      await tester.tap(find.byKey(const ValueKey('mtChair.save')));
      await tester.pumpAndSettle();

      expect(repository.statusChanges.single.$2, ChairStatus.inService);
      expect(find.text(ar.apiErrorChairHasBlockingTicket), findsOneWidget);
      expect(find.text(ar.mtChairsStatusOut), findsOneWidget);
    });

    testWidgets('a load failure shows the message', (tester) async {
      final repository = FakeMaintenanceChairsRepository()
        ..error = StateError('offline');
      await show(tester, detail, repository);

      expect(find.byKey(const ValueKey('mtChair.error')), findsOneWidget);
      expect(find.text(ar.mtChairsDetailLoadFailed), findsOneWidget);
    });
  });
}
