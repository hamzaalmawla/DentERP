import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/api_error_messages.dart';
import 'package:spu_dental/features/maintenance/tickets/view/ticket_detail_view.dart';
import 'package:spu_dental/features/maintenance/tickets/view/ticket_lookup_view.dart';
import 'package:spu_dental/features/maintenance/tickets/viewmodel/ticket_lookup_view_model.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/widgets/widgets.dart';

import '../../../shared/widgets/harness.dart';
import 'maintenance_tickets_fixtures.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));
  const offline = ApiError(code: ApiError.networkError);

  late FakeTicketsRepository repository;

  setUp(() => repository = FakeTicketsRepository());

  group('TicketLookupViewModel', () {
    late ProviderContainer container;

    setUp(() {
      container = ticketContainer(repository, FakeTicketPhotos());
      addTearDown(container.dispose);
    });

    test('test_us24_finds_the_ticket_with_its_chair', () async {
      container.listen(ticketLookupViewModelProvider(71), (_, _) {});
      final found = await container.read(
        ticketLookupViewModelProvider(71).future,
      );

      expect(found?.chairId, 21);
      expect(repository.found, [71]);
    });

    test('an unknown ticket is null, not a failure', () async {
      container.listen(ticketLookupViewModelProvider(999), (_, _) {});

      expect(
        await container.read(ticketLookupViewModelProvider(999).future),
        isNull,
      );
    });

    test(
      'a failure is not retried by itself, and refresh asks again',
      () async {
        repository.error = offline;
        final provider = ticketLookupViewModelProvider(70);
        container.listen(provider, (_, _) {});
        await expectLater(
          container.read(provider.future),
          throwsA(isA<ApiError>()),
        );
        expect(repository.found, [70]);

        await container.read(provider.notifier).refresh();
        expect(container.read(provider).error, offline);

        repository.error = null;
        await container.read(provider.notifier).refresh();
        expect(container.read(provider).value?.chairId, 13);
        expect(repository.found, [70, 70, 70]);
      },
    );
  });

  group('TicketLookupView', () {
    Future<void> show(
      WidgetTester tester,
      int ticketId, {
      Locale locale = const Locale('ar'),
    }) async {
      tester.view.physicalSize = const Size(1080, 4000);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: ticketOverrides(repository, FakeTicketPhotos()),
          child: harness(TicketLookupView(ticketId: ticketId), locale: locale),
        ),
      );
    }

    testWidgets('test_us24_shows_loading_and_then_the_ticket_in_arabic_rtl', (
      tester,
    ) async {
      await show(tester, 70);
      expect(find.byType(LoadingState), findsOneWidget);
      expect(find.text(ar.mtTicketsNumber(70)), findsOneWidget);

      await tester.pumpAndSettle();
      final detail = find.byType(TicketDetailView);
      expect(tester.widget<TicketDetailView>(detail).chairId, 13);
      expect(Directionality.of(tester.element(detail)), TextDirection.rtl);
      expect(find.byKey(const ValueKey('mtTicket.start')), findsOneWidget);
    });

    testWidgets('test_us19_a_resolved_ticket_opens_with_its_repair_note', (
      tester,
    ) async {
      repository
        ..status = 'resolved'
        ..unresolved = []
        ..resolved = [ticket(status: 'resolved')];
      await show(tester, 70);
      await tester.pumpAndSettle();

      expect(find.text(ar.mtTicketsStatusResolved), findsWidgets);
      expect(find.byKey(const ValueKey('mtTicket.resolution')), findsOne);
      expect(find.byKey(const ValueKey('mtTicket.start')), findsNothing);
      expect(find.byKey(const ValueKey('mtTicket.resolve')), findsNothing);
    });

    for (final (locale, l10n) in [
      (const Locale('ar'), ar),
      (const Locale('en'), en),
    ]) {
      testWidgets('an unknown ticket says so without a retry in $locale', (
        tester,
      ) async {
        await show(tester, 999, locale: locale);
        await tester.pumpAndSettle();

        expect(find.text(l10n.mtTicketsNotAvailable), findsOneWidget);
        expect(find.text(l10n.widgetsRetry), findsNothing);
        expect(find.byType(LoadingState), findsNothing);
      });
    }

    testWidgets('a network error offers a retry that opens the ticket', (
      tester,
    ) async {
      repository.error = offline;
      await show(tester, 70);
      await tester.pumpAndSettle();
      expect(find.text(offline.localizedMessage(ar)), findsOneWidget);
      expect(find.byType(TicketDetailView), findsNothing);

      repository.error = null;
      await tester.tap(find.text(ar.widgetsRetry));
      await tester.pumpAndSettle();
      expect(find.byType(TicketDetailView), findsOneWidget);
    });
  });
}
