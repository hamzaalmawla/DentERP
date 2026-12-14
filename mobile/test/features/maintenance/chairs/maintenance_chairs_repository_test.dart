import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/maintenance/chairs/model/maintenance_chairs_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../../core/api/fake_adapter.dart';
import 'maintenance_chairs_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late Map<String, FakeResponse> answers;
  late MaintenanceChairsRepository repository;

  setUp(() {
    events = AuthSessionEvents();
    answers = {
      'clinics/': FakeResponse(200, [clinicJson(), clinicJson(id: 9)]),
      'tickets/': FakeResponse(200, [ticketJson(ageDays: 3)]),
      'chairs/13/history/': FakeResponse(200, historyJson()),
      'chairs/13/status/': FakeResponse(200, statusResultJson()),
    };
    adapter = FakeAdapter((options) async {
      final match =
          answers.entries.where((a) => options.path.endsWith(a.key)).toList()
            ..sort((a, b) => b.key.length.compareTo(a.key.length));
      return match.first.value;
    });
    repository = ApiMaintenanceChairsRepository(
      ApiClient(
        createApiDio(
          baseUrl: 'http://api.test/api/v1/',
          tokenStore: InMemoryTokenStore(
            const AuthTokens(access: 'acc', refresh: 'ref'),
          ),
          sessionEvents: events,
          activeRole: () => 'technician',
          language: () => 'ar',
          adapter: adapter,
        ),
      ),
    );
  });

  tearDown(() => events.close());

  test('test_mt02_clinics_reads_the_clinics_with_chair_status', () async {
    final clinics = await repository.clinics();

    expect(clinics.map((c) => c.id), [4, 9]);
    expect(clinics.first.chairsInService, 2);
    expect(clinics.first.chairsOutOfService, 1);
    expect(clinics.first.chairs!.map((c) => (c.id, c.status)), [
      (13, ChairStatus.outOfService),
      (11, ChairStatus.inService),
      (12, ChairStatus.inService),
    ]);
    final request = adapter.to('clinics/').single;
    expect(request.method, 'GET');
    expect(request.queryParameters, {'with': 'chair_status'});
  });

  test('test_mt02_open_tickets_reads_the_unresolved_tickets', () async {
    final tickets = await repository.openTickets();

    expect(tickets.single.id, 70);
    expect(tickets.single.ageDays, 3);
    final request = adapter.to('tickets/').single;
    expect(request.method, 'GET');
    expect(request.queryParameters, {'unresolved': '1'});
  });

  test('test_mt08_history_reads_the_chair_rounds_and_tickets', () async {
    final history = await repository.history(13);

    expect(history.chairId, 13);
    expect(history.status, ChairStatus.outOfService);
    expect(history.rounds.map((r) => r.roundId), [40, 41]);
    expect(history.tickets.map((t) => t.id), [60, 70]);
    expect(history.tickets.first.events.map((e) => e.toStatus), [
      TicketStatus.open,
      TicketStatus.inProgress,
      TicketStatus.resolved,
    ]);
    expect(adapter.to('chairs/13/history/').single.method, 'GET');
  });

  test('test_mt07_set_status_sends_the_status_and_reason', () async {
    final result = await repository.setStatus(
      13,
      ChairStatus.outOfService,
      'صيانة دورية',
    );

    expect(result.status, ChairStatus.outOfService);
    expect(result.statusReason, 'صيانة دورية');
    final request = adapter.to('chairs/13/status/').single;
    expect(request.method, 'POST');
    expect(request.data, {'status': 'out_of_service', 'reason': 'صيانة دورية'});
  });

  test('a refusal is thrown as an ApiError with its code', () async {
    answers['chairs/13/status/'] = const FakeResponse(409, {
      'code': 'chair_has_blocking_ticket',
      'message': 'blocked',
      'details': <String, Object?>{},
    });

    await expectLater(
      repository.setStatus(13, ChairStatus.inService, 'تم الإصلاح'),
      throwsA(
        isA<ApiError>().having(
          (e) => e.code,
          'code',
          'chair_has_blocking_ticket',
        ),
      ),
    );
  });
}
