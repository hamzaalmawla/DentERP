import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spu_dental/app.dart';
import 'package:spu_dental/core/router/app_router.dart';
import 'package:spu_dental/core/router/placeholder_tab.dart';
import 'package:spu_dental/core/router/role_shell.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/features/maintenance/chairs/view/chair_detail_view.dart';
import 'package:spu_dental/features/maintenance/chairs/view/maintenance_clinics_view.dart';
import 'package:spu_dental/features/maintenance/chairs/viewmodel/maintenance_chairs_providers.dart';
import 'package:spu_dental/features/maintenance/maintenance_routes.dart';
import 'package:spu_dental/features/maintenance/rounds/view/maintenance_round_view.dart';
import 'package:spu_dental/features/maintenance/rounds/viewmodel/maintenance_round_providers.dart';
import 'package:spu_dental/features/maintenance/tickets/view/maintenance_tickets_view.dart';
import 'package:spu_dental/features/maintenance/tickets/view/ticket_detail_view.dart';
import 'package:spu_dental/features/maintenance/tickets/viewmodel/maintenance_tickets_providers.dart';
import 'package:spu_dental/features/maintenance/tickets/viewmodel/ticket_list_view_model.dart';
import 'package:spu_dental/features/notifications/model/notification_target.dart';
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'chairs/maintenance_chairs_fixtures.dart' as chairs;
import 'rounds/maintenance_round_fixtures.dart' as rounds;
import 'tickets/maintenance_tickets_fixtures.dart' as tickets;

/// A technician who stays logged in, without the network.
class _Technician extends AuthSessionController {
  @override
  AuthSession build() => const AuthLoggedIn([Role.technician]);
}

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));

  late chairs.FakeMaintenanceChairsRepository chairsRepository;
  late tickets.FakeTicketsRepository ticketsRepository;
  late ProviderContainer container;

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    chairsRepository = chairs.FakeMaintenanceChairsRepository();
    ticketsRepository = tickets.FakeTicketsRepository();
    container = ProviderContainer(
      overrides: [
        authSessionProvider.overrideWith(_Technician.new),
        maintenanceChairsRepositoryProvider.overrideWithValue(chairsRepository),
        maintenanceRoundRepositoryProvider.overrideWithValue(
          rounds.FakeRoundRepository(),
        ),
        roundPhotosProvider.overrideWithValue(rounds.FakeRoundPhotos()),
        maintenanceRoundClockProvider.overrideWithValue(() => rounds.testNow),
        maintenanceTicketsRepositoryProvider.overrideWithValue(
          ticketsRepository,
        ),
        ticketPhotosProvider.overrideWithValue(tickets.FakeTicketPhotos()),
        ticketRepairClockProvider.overrideWithValue(() => tickets.testNow),
        // One lookups for every screen of the interface.
        lookupsProvider.overrideWith((ref) async => rounds.roundLookups()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SpuDentalApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  String location() => container.read(appRouterProvider).state.uri.toString();

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(ValueKey(key));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  void expectInsideTheShell() {
    expect(find.byType(RoleShell), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  }

  testWidgets('test_mt02_a_technician_lands_on_the_clinics_in_arabic_rtl', (
    tester,
  ) async {
    await start(tester);

    expect(location(), MaintenanceRoutes.clinics);
    expect(find.byType(MaintenanceClinicsView), findsOneWidget);
    expect(find.byType(PlaceholderTab), findsNothing);
    expect(find.widgetWithText(AppBar, ar.mtChairsTitle), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(MaintenanceClinicsView))),
      TextDirection.rtl,
    );
    expectInsideTheShell();
  });

  testWidgets('test_mt07_a_chair_opens_its_detail_inside_the_tab', (
    tester,
  ) async {
    await start(tester);
    await tapKey(tester, 'mtChairs.clinicTile.4');
    await tapKey(tester, 'mtChairs.chair.13');

    expect(find.byType(ChairDetailView), findsOneWidget);
    expectInsideTheShell();

    await back(tester);
    expect(find.byType(ChairDetailView), findsNothing);
    expect(find.byType(MaintenanceClinicsView), findsOneWidget);
  });

  testWidgets('test_us18_the_round_opens_from_the_clinics_top_bar', (
    tester,
  ) async {
    await start(tester);
    await tapKey(tester, 'mtChairs.round');

    expect(location(), '/maintenance/clinics/round');
    expect(MaintenanceRoutes.round(), '/maintenance/clinics/round');
    expect(find.byType(MaintenanceRoundView), findsOneWidget);
    expectInsideTheShell();
  });

  testWidgets('test_us18_back_from_the_round_loads_clinics_and_tickets_again', (
    tester,
  ) async {
    await start(tester);
    // The ticket list is already open in its own tab.
    final list = container.listen(ticketListViewModelProvider, (_, _) {});
    addTearDown(list.close);
    await tester.pumpAndSettle();
    final clinicLoads = chairsRepository.clinicLoads;
    final ticketLoads = ticketsRepository.listed.length;
    await tapKey(tester, 'mtChairs.round');
    expect(chairsRepository.clinicLoads, clinicLoads);

    await back(tester);

    expect(location(), MaintenanceRoutes.clinics);
    expect(find.byType(MaintenanceClinicsView), findsOneWidget);
    expect(chairsRepository.clinicLoads, clinicLoads + 1);
    expect(ticketsRepository.listed.length, ticketLoads + 1);
  });

  testWidgets('test_us19_the_tickets_tab_shows_the_ticket_list', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.text(ar.navTickets));
    await tester.pumpAndSettle();

    expect(location(), MaintenanceRoutes.tickets);
    expect(find.byType(MaintenanceTicketsView), findsOneWidget);
    expect(find.byType(PlaceholderTab), findsNothing);
    expectInsideTheShell();
  });

  testWidgets('test_us19_a_ticket_opens_its_detail_inside_the_tab', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.text(ar.navTickets));
    await tester.pumpAndSettle();
    await tapKey(tester, 'mtTickets.ticket.70');

    expect(find.byType(TicketDetailView), findsOneWidget);
    expectInsideTheShell();

    await back(tester);
    expect(find.byType(TicketDetailView), findsNothing);
    expect(find.byType(MaintenanceTicketsView), findsOneWidget);
  });

  /// Opens [target] as a tapped notification does.
  Future<void> tapNotification(WidgetTester tester, String target) async {
    NotificationOpener(
        GoRouterNotificationNavigator(container.read(appRouterProvider)),
      )
      ..roleChanged(Role.technician)
      ..open(target);
    await tester.pumpAndSettle();
  }

  testWidgets('test_us24_a_ticket_notification_opens_the_ticket_in_its_tab', (
    tester,
  ) async {
    await start(tester);
    await tapNotification(tester, 'ticket:70');

    expect(location(), '/maintenance/tickets/70');
    expect(MaintenanceRoutes.ticket(70), '/maintenance/tickets/70');
    expect(find.byType(TicketDetailView), findsOneWidget);
    expect(ticketsRepository.histories, [13]);
    expect(
      find.widgetWithText(NavigationBar, ar.navTickets),
      findsOneWidget,
    );
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
    expectInsideTheShell();

    await back(tester);
    expect(location(), MaintenanceRoutes.tickets);
    expect(find.byType(TicketDetailView), findsNothing);
    expect(find.byType(MaintenanceTicketsView), findsOneWidget);
  });

  testWidgets('test_us24_a_second_notification_shows_the_second_ticket', (
    tester,
  ) async {
    await start(tester);
    await tapNotification(tester, 'ticket:70');
    await tapNotification(tester, 'ticket:71');

    expect(location(), '/maintenance/tickets/71');
    expect(
      tester.widget<TicketDetailView>(find.byType(TicketDetailView)).ticketId,
      71,
    );
    expect(ticketsRepository.histories, [13, 21]);
    expect(find.byKey(const ValueKey('mtTicket.error')), findsNothing);
  });

  testWidgets('test_us24_an_unknown_ticket_says_so_and_back_shows_the_list', (
    tester,
  ) async {
    await start(tester);
    await tapNotification(tester, 'ticket:999');

    expect(find.text(ar.mtTicketsNotAvailable), findsOneWidget);
    expectInsideTheShell();

    await back(tester);
    expect(find.byType(MaintenanceTicketsView), findsOneWidget);
  });

  testWidgets('a ticket id that is not a number goes to the Tickets tab', (
    tester,
  ) async {
    await start(tester);
    container.read(appRouterProvider).go('/maintenance/tickets/abc');
    await tester.pumpAndSettle();

    expect(location(), MaintenanceRoutes.tickets);
    expect(find.byType(MaintenanceTicketsView), findsOneWidget);
    expect(ticketsRepository.found, isEmpty);
  });
}
