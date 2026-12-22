import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/maintenance/tickets/model/maintenance_tickets.dart';
import 'package:spu_dental/features/maintenance/tickets/model/maintenance_tickets_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/maintenance.dart';

import '../../../core/api/fake_adapter.dart';
import 'maintenance_tickets_fixtures.dart';

void main() {
  late AuthSessionEvents events;
  late FakeAdapter adapter;
  late Map<String, FakeResponse> answers;
  late MaintenanceTicketsRepository repository;

  MaintenanceTicketsRepository repositoryOn(FakeAdapter adapter) =>
      ApiMaintenanceTicketsRepository(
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

  setUp(() {
    events = AuthSessionEvents();
    answers = {
      'clinics/': FakeResponse(200, [clinicJson(), clinicJson(id: 9)]),
      'tickets/': FakeResponse(200, [ticketJson(ageDays: 3)]),
      'chairs/13/history/': FakeResponse(200, <String, Object?>{
        'chair_id': 13,
        'clinic_id': 4,
        'status': 'out_of_service',
        'rounds': <Object?>[],
        'tickets': [ticketWithEventsJson(status: 'in_progress')],
      }),
      'tickets/70/start/': FakeResponse(200, ticketJson(status: 'in_progress')),
      'tickets/70/external/': FakeResponse(
        200,
        ticketJson(status: 'external_repair', external: true),
      ),
      'tickets/70/resolve/': FakeResponse(
        200,
        ticketJson(status: 'resolved', resolution: 'تم التبديل'),
      ),
    };
    adapter = FakeAdapter((options) async {
      final match =
          answers.entries.where((a) => options.path.endsWith(a.key)).toList()
            ..sort((a, b) => b.key.length.compareTo(a.key.length));
      return match.first.value;
    });
    repository = repositoryOn(adapter);
  });

  tearDown(() => events.close());

  test('test_mt05_clinics_reads_the_clinics_with_their_chairs', () async {
    final clinics = await repository.clinics();

    expect(clinics.map((c) => c.id), [4, 9]);
    final request = adapter.to('clinics/').single;
    expect(request.method, 'GET');
    expect(request.queryParameters, {'with': 'chair_status'});
  });

  test('test_mt05_unresolved_list_asks_for_unresolved_tickets', () async {
    final tickets = await repository.tickets(TicketFilter.unresolved);

    expect(tickets.single.id, 70);
    expect(tickets.single.ageDays, 3);
    final request = adapter.to('tickets/').single;
    expect(request.method, 'GET');
    expect(request.queryParameters, {'unresolved': '1'});
  });

  test('test_mt05_resolved_list_asks_for_resolved_tickets', () async {
    await repository.tickets(TicketFilter.resolved);

    expect(adapter.to('tickets/').single.queryParameters, {
      'status': 'resolved',
    });
  });

  group('find', () {
    /// The unresolved tickets and the resolved ones, as the API filters them.
    void answerLists({
      List<Map<String, Object?>> unresolved = const [],
      List<Map<String, Object?>> resolved = const [],
    }) {
      adapter = FakeAdapter(
        (options) async => FakeResponse(
          200,
          options.queryParameters['status'] == 'resolved'
              ? resolved
              : unresolved,
        ),
      );
      repository = repositoryOn(adapter);
    }

    test('test_us24_an_unresolved_ticket_is_found_with_one_read', () async {
      answerLists(
        unresolved: [ticketJson(id: 71, chairId: 21), ticketJson()],
        resolved: [ticketJson(id: 60, status: 'resolved')],
      );

      final found = await repository.find(70);

      expect(found?.id, 70);
      expect(found?.chairId, 13);
      expect(adapter.to('tickets/').map((r) => r.queryParameters), [
        {'unresolved': '1'},
      ]);
    });

    test('test_us24_a_resolved_ticket_is_found_with_a_second_read', () async {
      answerLists(
        unresolved: [ticketJson()],
        resolved: [ticketJson(id: 60, chairId: 12, status: 'resolved')],
      );

      final found = await repository.find(60);

      expect(found?.chairId, 12);
      expect(found?.status, TicketStatus.resolved);
      expect(adapter.to('tickets/').map((r) => r.queryParameters), [
        {'unresolved': '1'},
        {'status': 'resolved'},
      ]);
    });

    test('a ticket the API does not list is null', () async {
      answerLists(unresolved: [ticketJson()]);

      expect(await repository.find(999), isNull);
    });

    test('a failure is thrown as an ApiError', () async {
      answers['tickets/'] = const FakeResponse(403, {
        'code': 'permission_denied',
        'message': 'x',
      });

      await expectLater(
        repository.find(70),
        throwsA(
          isA<ApiError>().having((e) => e.code, 'code', 'permission_denied'),
        ),
      );
    });
  });

  test('test_mt05_history_reads_the_ticket_with_its_moves', () async {
    final history = await repository.history(13);

    final ticket = ticketIn(history, 70)!;
    expect(ticket.status, TicketStatus.inProgress);
    expect(ticket.events.map((e) => e.toStatus), [
      TicketStatus.inProgress,
      TicketStatus.open,
    ]);
    expect(adapter.to('chairs/13/history/').single.method, 'GET');
  });

  test('test_mt05_start_posts_with_no_body', () async {
    final ticket = await repository.start(70);

    expect(ticket.status, TicketStatus.inProgress);
    final request = adapter.to('tickets/70/start/').single;
    expect(request.method, 'POST');
    expect(request.data, isNull);
  });

  test('test_mt05_external_sends_the_note', () async {
    final ticket = await repository.markExternal(70, 'أرسلت للوكيل');

    expect(ticket.status, TicketStatus.externalRepair);
    expect(ticket.isExternal, isTrue);
    final request = adapter.to('tickets/70/external/').single;
    expect(request.method, 'POST');
    expect(request.data, {'note': 'أرسلت للوكيل'});
  });

  test('test_us19_resolve_sends_the_repair_note_and_photos', () async {
    final ticket = await repository.resolve(
      70,
      const TicketResolveRequest(resolution: 'تم التبديل', mediaIds: [900]),
    );

    expect(ticket.status, TicketStatus.resolved);
    final request = adapter.to('tickets/70/resolve/').single;
    expect(request.method, 'POST');
    expect(request.data, {
      'resolution': 'تم التبديل',
      'media_ids': [900],
    });
  });

  test('a refusal is thrown as an ApiError with its code', () async {
    answers['tickets/70/start/'] = const FakeResponse(409, {
      'code': 'ticket_status',
      'message': 'not open',
      'details': <String, Object?>{},
    });

    await expectLater(
      repository.start(70),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'ticket_status')),
    );
  });
}
