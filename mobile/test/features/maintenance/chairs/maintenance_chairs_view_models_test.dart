import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/maintenance/chairs/model/maintenance_chairs.dart';
import 'package:spu_dental/features/maintenance/chairs/viewmodel/chair_detail_view_model.dart';
import 'package:spu_dental/features/maintenance/chairs/viewmodel/maintenance_clinics_view_model.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'maintenance_chairs_fixtures.dart';

const _blocked = ApiError(
  code: 'chair_has_blocking_ticket',
  message: 'blocked',
  statusCode: 409,
);

void main() {
  group('MaintenanceClinicsViewModel', () {
    test('test_mt02_loads_clinics_with_counts_and_tickets_by_age', () async {
      final container = maintenanceChairsContainer(
        FakeMaintenanceChairsRepository(),
      );
      addTearDown(container.dispose);

      final state = await container.read(
        maintenanceClinicsViewModelProvider.future,
      );

      expect(state.clinics.map((c) => c.clinic.id), [4, 9]);
      expect(state.clinics.first.outOfService, 1);
      expect(state.openTickets, 4);
      expect(state.ticketAges, {
        TicketAge.today: 1,
        TicketAge.days1To2: 1,
        TicketAge.days3To6: 1,
        TicketAge.week: 1,
      });
    });

    test('a failure of either call shows as the error', () async {
      final repository = FakeMaintenanceChairsRepository()
        ..error = _blocked
        ..failing = 'tickets';
      final container = maintenanceChairsContainer(repository);
      addTearDown(container.dispose);
      final sub = container.listen(
        maintenanceClinicsViewModelProvider,
        (_, _) {},
      );
      addTearDown(sub.close);

      await expectLater(
        container.read(maintenanceClinicsViewModelProvider.future),
        throwsA(_blocked),
      );
      expect(
        container.read(maintenanceClinicsViewModelProvider).error,
        _blocked,
      );
    });

    test('refresh loads again', () async {
      final repository = FakeMaintenanceChairsRepository();
      final container = maintenanceChairsContainer(repository);
      addTearDown(container.dispose);
      final sub = container.listen(
        maintenanceClinicsViewModelProvider,
        (_, _) {},
      );
      addTearDown(sub.close);
      await container.read(maintenanceClinicsViewModelProvider.future);

      repository.ticketList = const [];
      await container
          .read(maintenanceClinicsViewModelProvider.notifier)
          .refresh();

      expect(repository.clinicLoads, 2);
      expect(
        container.read(maintenanceClinicsViewModelProvider).value!.openTickets,
        0,
      );
    });
  });

  group('ChairDetailViewModel', () {
    Future<(ProviderContainer, FakeMaintenanceChairsRepository)> open(
      FakeMaintenanceChairsRepository repository, {
      bool lookupsFail = false,
    }) async {
      final container = maintenanceChairsContainer(
        repository,
        lookupsFail: lookupsFail,
      );
      addTearDown(container.dispose);
      final sub = container.listen(
        chairDetailViewModelProvider(13),
        (_, _) {},
      );
      addTearDown(sub.close);
      await container.read(chairDetailViewModelProvider(13).future);
      return (container, repository);
    }

    ChairDetailViewModel vm(ProviderContainer c) =>
        c.read(chairDetailViewModelProvider(13).notifier);

    ChairDetailState state(ProviderContainer c) =>
        c.read(chairDetailViewModelProvider(13)).value!;

    test('test_mt08_loads_the_chair_history_with_names', () async {
      final (c, repository) = await open(FakeMaintenanceChairsRepository());

      expect(repository.historyLoads, [13]);
      expect(state(c).detail.status, ChairStatus.outOfService);
      expect(state(c).detail.tickets.map((t) => t.id), [70, 60]);
      expect(state(c).detail.categoryName(1), 'تسرب ماء');
    });

    test('shows the history without names when the lookups fail', () async {
      final (c, _) = await open(
        FakeMaintenanceChairsRepository(),
        lookupsFail: true,
      );

      expect(state(c).detail.tickets, hasLength(2));
      expect(state(c).detail.categoryName(1), isNull);
    });

    test('test_mt07_status_change_needs_a_reason', () async {
      final (c, repository) = await open(
        FakeMaintenanceChairsRepository(chairHistory: quietHistory()),
      );

      final empty = await vm(c).changeStatus('');
      final blank = await vm(c).changeStatus('   ');

      expect(empty, isA<ChairStatusInvalid>());
      expect((empty as ChairStatusInvalid).problem, ChairReasonProblem.empty);
      expect(blank, isA<ChairStatusInvalid>());
      expect(repository.statusChanges, isEmpty);
      expect(state(c).detail.status, ChairStatus.inService);
    });

    test('a reason too long is refused before sending', () async {
      final (c, repository) = await open(
        FakeMaintenanceChairsRepository(chairHistory: quietHistory()),
      );

      final outcome = await vm(c).changeStatus('a' * 501);

      expect(
        (outcome as ChairStatusInvalid).problem,
        ChairReasonProblem.tooLong,
      );
      expect(repository.statusChanges, isEmpty);
    });

    test('test_mt07_takes_a_chair_out_of_service_with_its_reason', () async {
      final (c, repository) = await open(
        FakeMaintenanceChairsRepository(chairHistory: quietHistory()),
      );
      final clinicsSub = c.listen(
        maintenanceClinicsViewModelProvider,
        (_, _) {},
      );
      addTearDown(clinicsSub.close);
      await c.read(maintenanceClinicsViewModelProvider.future);

      final outcome = await vm(c).changeStatus('  صيانة دورية ');
      await c.read(maintenanceClinicsViewModelProvider.future);

      expect(outcome, isA<ChairStatusChanged>());
      expect(repository.statusChanges.single, (
        13,
        ChairStatus.outOfService,
        'صيانة دورية',
      ));
      expect(state(c).detail.status, ChairStatus.outOfService);
      expect(state(c).saving, isFalse);
      // The history and the clinics list are loaded again.
      expect(repository.historyLoads, [13, 13]);
      expect(repository.clinicLoads, 2);
    });

    test('test_mt07_puts_a_chair_back_in_service', () async {
      final (c, repository) = await open(
        FakeMaintenanceChairsRepository(
          chairHistory: quietHistory(status: 'out_of_service'),
        ),
      );

      final outcome = await vm(c).changeStatus('تم الإصلاح');

      expect(outcome, isA<ChairStatusChanged>());
      expect(repository.statusChanges.single.$2, ChairStatus.inService);
      expect(state(c).detail.status, ChairStatus.inService);
    });

    test('test_mt06_an_open_blocking_ticket_stops_putting_back', () async {
      final (c, repository) = await open(FakeMaintenanceChairsRepository());

      final outcome = await vm(c).changeStatus('تم الإصلاح');

      expect(outcome, isA<ChairStatusNotAllowed>());
      expect(repository.statusChanges, isEmpty);
    });

    test('a refusal keeps the status and reloads the history', () async {
      final repository = FakeMaintenanceChairsRepository(
        chairHistory: quietHistory(status: 'out_of_service'),
      );
      final (c, _) = await open(repository);
      repository
        ..error = _blocked
        ..failing = 'status'
        ..historyValue = historyOf();

      final outcome = await vm(c).changeStatus('تم الإصلاح');

      expect((outcome as ChairStatusFailed).error, _blocked);
      expect(state(c).saving, isFalse);
      expect(state(c).detail.status, ChairStatus.outOfService);
      // The blocking ticket opened meanwhile now shows.
      expect(state(c).detail.blockingTicket?.id, 70);
    });

    test('a second change while one is on its way is ignored', () async {
      final repository = FakeMaintenanceChairsRepository(
        chairHistory: quietHistory(),
      )..gate = Completer<void>();
      final (c, _) = await open(repository);

      final first = vm(c).changeStatus('صيانة');
      expect(state(c).saving, isTrue);
      final second = await vm(c).changeStatus('صيانة');
      repository.gate!.complete();

      expect(second, isA<ChairStatusBusy>());
      expect(await first, isA<ChairStatusChanged>());
      expect(repository.statusChanges, hasLength(1));
    });

    test('a load failure shows as the error; refresh retries', () async {
      final repository = FakeMaintenanceChairsRepository()
        ..error = _blocked
        ..failing = 'history';
      final container = maintenanceChairsContainer(repository);
      addTearDown(container.dispose);
      final sub = container.listen(
        chairDetailViewModelProvider(13),
        (_, _) {},
      );
      addTearDown(sub.close);
      await expectLater(
        container.read(chairDetailViewModelProvider(13).future),
        throwsA(_blocked),
      );

      repository.error = null;
      await container.read(chairDetailViewModelProvider(13).notifier).refresh();

      expect(
        container.read(chairDetailViewModelProvider(13)).value?.detail.status,
        ChairStatus.outOfService,
      );
    });
  });
}
