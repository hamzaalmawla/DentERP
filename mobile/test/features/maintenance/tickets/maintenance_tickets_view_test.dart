import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/features/maintenance/tickets/model/maintenance_tickets.dart';
import 'package:spu_dental/features/maintenance/tickets/model/ticket_photos.dart';
import 'package:spu_dental/features/maintenance/tickets/view/maintenance_tickets_view.dart';
import 'package:spu_dental/features/maintenance/tickets/view/ticket_detail_view.dart';
import 'package:spu_dental/l10n/app_localizations.dart';

import '../../../shared/widgets/harness.dart';
import 'maintenance_tickets_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  late FakeTicketsRepository repository;
  late FakeTicketPhotos photos;

  void tall(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
  }

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    String status = 'open',
    Locale locale = const Locale('ar'),
    void Function(FakeTicketPhotos photos)? before,
  }) async {
    tall(tester);
    repository = FakeTicketsRepository(status: status);
    photos = FakeTicketPhotos();
    before?.call(photos);
    await tester.pumpWidget(
      ProviderScope(
        overrides: ticketOverrides(repository, photos),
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

  const detail70 = TicketDetailView(ticketId: 70, chairId: 13);

  group('MaintenanceTicketsView', () {
    testWidgets(
      'test_us19_lists_unresolved_tickets_oldest_first_in_arabic_rtl',
      (tester) async {
        await show(tester, const MaintenanceTicketsView());

        expect(
          Directionality.of(
            tester.element(find.byType(MaintenanceTicketsView)),
          ),
          TextDirection.rtl,
        );
        expect(find.text(ar.mtTicketsTitle), findsOneWidget);
        expect(
          find.text(ar.mtTicketsNumberWithCategory(70, 'تسرب ماء')),
          findsOneWidget,
        );
        expect(find.text(ar.mtTicketsPlace('2', 3)), findsOneWidget);
        expect(find.text(ar.mtTicketsPlace('10', 1)), findsOneWidget);
        expect(find.text(ar.mtTicketsAge(8)), findsOneWidget);
        expect(find.text(ar.mtTicketsBlocksChair), findsOneWidget);
        // The 8-day-old leak comes before the 2-day-old light.
        expect(
          tester
              .getTopLeft(find.byKey(const ValueKey('mtTickets.ticket.70')))
              .dy,
          lessThan(
            tester
                .getTopLeft(find.byKey(const ValueKey('mtTickets.ticket.71')))
                .dy,
          ),
        );
      },
    );

    testWidgets('the resolved filter shows the resolved tickets', (
      tester,
    ) async {
      await show(
        tester,
        const MaintenanceTicketsView(),
        locale: const Locale('en'),
      );

      await tapKey(tester, 'mtTickets.filter.resolved');

      expect(repository.listed.last, TicketFilter.resolved);
      expect(find.byKey(const ValueKey('mtTickets.ticket.61')), findsOne);
      expect(find.byKey(const ValueKey('mtTickets.ticket.70')), findsNothing);
    });

    testWidgets('an empty list says so', (tester) async {
      tall(tester);
      repository = FakeTicketsRepository()..unresolved = [];
      photos = FakeTicketPhotos();
      await tester.pumpWidget(
        ProviderScope(
          overrides: ticketOverrides(repository, photos),
          child: harness(const MaintenanceTicketsView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(ar.mtTicketsEmptyUnresolved), findsOneWidget);
    });

    testWidgets('a failure shows a retry', (tester) async {
      tall(tester);
      repository = FakeTicketsRepository()
        ..error = const ApiError(code: ApiError.networkError)
        ..failing = 'tickets';
      photos = FakeTicketPhotos();
      await tester.pumpWidget(
        ProviderScope(
          overrides: ticketOverrides(repository, photos),
          child: harness(const MaintenanceTicketsView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mtTickets.error')), findsOneWidget);

      repository.error = null;
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('mtTickets.ticket.70')), findsOne);
    });

    testWidgets('a ticket opens to its detail', (tester) async {
      await show(tester, const MaintenanceTicketsView());

      await tapKey(tester, 'mtTickets.ticket.70');

      expect(find.byType(TicketDetailView), findsOneWidget);
      expect(repository.histories, [13]);
      expect(find.byKey(const ValueKey('mtTicket.start')), findsOneWidget);
    });
  });

  group('TicketDetailView', () {
    testWidgets('test_us19_open_ticket_offers_only_start', (tester) async {
      await show(tester, detail70);

      expect(
        Directionality.of(tester.element(find.byType(TicketDetailView))),
        TextDirection.rtl,
      );
      expect(find.byKey(const ValueKey('mtTicket.start')), findsOneWidget);
      expect(find.byKey(const ValueKey('mtTicket.external')), findsNothing);
      expect(find.byKey(const ValueKey('mtTicket.resolve')), findsNothing);
      expect(find.text(ar.mtTicketsPlace('2', 3)), findsOneWidget);
      expect(find.text('الماء يتسرب من الخرطوم'), findsOneWidget);
    });

    testWidgets(
      'test_us19_start_then_in_progress_offers_external_and_resolve',
      (tester) async {
        await show(tester, detail70);

        await tapKey(tester, 'mtTicket.start');

        expect(repository.started, [70]);
        expect(find.text(ar.mtTicketsStarted(70)), findsOneWidget);
        expect(find.byKey(const ValueKey('mtTicket.start')), findsNothing);
        expect(find.byKey(const ValueKey('mtTicket.external')), findsOneWidget);
        expect(find.byKey(const ValueKey('mtTicket.resolve')), findsOneWidget);
        // The history now has the move to in progress.
        expect(find.byKey(const ValueKey('mtTicket.event.1')), findsOneWidget);
      },
    );

    testWidgets('test_us19_external_needs_a_note', (tester) async {
      await show(tester, detail70, status: 'in_progress');

      await tapKey(tester, 'mtTicket.external');
      await tester.tap(find.byKey(const ValueKey('mtTicket.externalSend')));
      await tester.pumpAndSettle();

      expect(find.text(ar.mtTicketsNoteRequired), findsOneWidget);
      expect(repository.external, isEmpty);

      await tester.enterText(
        find.byKey(const ValueKey('mtTicket.externalNote')),
        'أرسلت المضخة إلى الوكيل',
      );
      await tester.tap(find.byKey(const ValueKey('mtTicket.externalSend')));
      await tester.pumpAndSettle();

      expect(repository.external, [(70, 'أرسلت المضخة إلى الوكيل')]);
      expect(find.text(ar.mtTicketsSentExternal(70)), findsOneWidget);
      expect(find.byKey(const ValueKey('mtTicket.external')), findsNothing);
      expect(find.byKey(const ValueKey('mtTicket.resolve')), findsOneWidget);
      expect(find.text(ar.mtTicketsRepairedOutside), findsOneWidget);
      expect(find.text('أرسلت المضخة إلى الوكيل'), findsOneWidget);
    });

    testWidgets('test_us19_resolve_needs_a_note_then_sends_note_and_photos', (
      tester,
    ) async {
      await show(
        tester,
        detail70,
        status: 'external_repair',
        locale: const Locale('en'),
      );
      expect(
        Directionality.of(tester.element(find.byType(TicketDetailView))),
        TextDirection.ltr,
      );
      // The history: open, in progress, external repair with its note.
      for (final i in [0, 1, 2]) {
        expect(find.byKey(ValueKey('mtTicket.event.$i')), findsOneWidget);
      }
      expect(find.text('أرسلت المضخة إلى الوكيل'), findsOneWidget);

      await tapKey(tester, 'mtTicket.resolve');
      expect(find.text(en.mtTicketsNoteRequired), findsOneWidget);
      expect(repository.resolvedWith, isEmpty);

      await tester.enterText(
        find.byKey(const ValueKey('mtTicket.repairNote')),
        'Replaced the hose',
      );
      await tapKey(tester, 'mtTicket.takePhoto');
      expect(find.byKey(const ValueKey('mtTicket.photo.1')), findsOneWidget);
      expect(find.text(en.uploadsWaiting), findsOneWidget);

      await tapKey(tester, 'mtTicket.resolve');
      expect(
        find.byKey(const ValueKey('mtTicket.problem.photoWaiting')),
        findsOneWidget,
      );
      expect(repository.resolvedWith, isEmpty);

      photos.setState(1, UploadState.uploaded, mediaId: 900);
      await tester.pumpAndSettle();
      await tapKey(tester, 'mtTicket.resolve');

      final (id, request) = repository.resolvedWith.single;
      expect(id, 70);
      expect(request.resolution, 'Replaced the hose');
      expect(request.mediaIds, [900]);
      expect(find.text(en.mtTicketsResolvedMessage(70)), findsOneWidget);
      expect(find.byKey(const ValueKey('mtTicket.resolve')), findsNothing);
      expect(find.byKey(const ValueKey('mtTicket.resolution')), findsOneWidget);
    });

    testWidgets('a failed photo can be retried or removed', (tester) async {
      await show(tester, detail70, status: 'in_progress');
      await tapKey(tester, 'mtTicket.choosePhoto');
      photos.setState(1, UploadState.failed);
      await tester.pumpAndSettle();

      await tapKey(tester, 'mtTicket.photo.1.retry');
      expect(photos.retried, [1]);

      await tapKey(tester, 'mtTicket.photo.1.remove');
      expect(photos.removed, [1]);
      expect(find.byKey(const ValueKey('mtTicket.photo.1')), findsNothing);
    });

    testWidgets('test_us19_resolved_ticket_offers_no_action', (tester) async {
      await show(tester, detail70, status: 'resolved');

      expect(find.byKey(const ValueKey('mtTicket.start')), findsNothing);
      expect(find.byKey(const ValueKey('mtTicket.external')), findsNothing);
      expect(find.byKey(const ValueKey('mtTicket.resolve')), findsNothing);
      expect(
        find.text(ar.mtTicketsResolution('تم تبديل الخرطوم')),
        findsOneWidget,
      );
    });

    testWidgets('an API refusal shows its message', (tester) async {
      await show(tester, detail70);
      repository
        ..error = const ApiError(code: 'not_found', statusCode: 404)
        ..failing = 'start';

      await tapKey(tester, 'mtTicket.start');

      expect(find.text(ar.apiErrorNotFound), findsOneWidget);
    });

    testWidgets('the photo of a repair closed unfinished is back', (
      tester,
    ) async {
      await show(
        tester,
        detail70,
        status: 'in_progress',
        before: (photos) => photos.leftBehind(repairPhotosOwner(70)),
      );
      expect(find.text(ar.uploadsRestored), findsOneWidget);

      await tapKey(tester, 'mtTicket.photo.1.remove');
      expect(photos.removed, [1]);
      expect(find.text(ar.uploadsRestored), findsNothing);
    });
  });
}
