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
import 'package:spu_dental/l10n/app_localizations.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'chairs/maintenance_chairs_fixtures.dart' as chairs;
import 'rounds/maintenance_round_fixtures.dart' as rounds;

/// A technician who stays logged in, without the network.
class _Technician extends AuthSessionController {
  @override
  AuthSession build() => const AuthLoggedIn([Role.technician]);
}

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));

  late chairs.FakeMaintenanceChairsRepository chairsRepository;
  late ProviderContainer container;

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    chairsRepository = chairs.FakeMaintenanceChairsRepository();
    container = ProviderContainer(
      overrides: [
        authSessionProvider.overrideWith(_Technician.new),
        maintenanceChairsRepositoryProvider.overrideWithValue(chairsRepository),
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
}
