import '../../../../core/api/api_client.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/maintenance.dart';
import 'maintenance_tickets.dart';

/// A technician's tickets (MT-05, MT-06, US-19): the list, one ticket with its moves, and
/// start, external and resolve. Every failure is thrown as an `ApiError`.
abstract class MaintenanceTicketsRepository {
  /// `GET clinics/?with=chair_status`: the clinics with their chairs, to name each
  /// ticket's clinic and chair.
  Future<List<ClinicWithChairs>> clinics();

  /// `GET tickets/?unresolved=1` or `GET tickets/?status=resolved`.
  Future<List<Ticket>> tickets(TicketFilter filter);

  /// Ticket [ticketId]; null when the API does not list it for this user. The API has no
  /// single-ticket read, so it is looked for in `GET tickets/`: among the unresolved ones,
  /// then among the resolved ones.
  Future<Ticket?> find(int ticketId);

  /// `GET chairs/{id}/history/`: chair [chairId]'s tickets, each with every move. The API
  /// has no single-ticket read; a ticket's moves come with its chair's history.
  Future<ChairHistory> history(int chairId);

  /// `POST tickets/{id}/start/`: open → in progress.
  Future<Ticket> start(int ticketId);

  /// `POST tickets/{id}/external/`: in progress → external repair, with [note].
  Future<Ticket> markExternal(int ticketId, String note);

  /// `POST tickets/{id}/resolve/`: in progress or external repair → resolved, with the
  /// repair note and the photos' media ids.
  Future<Ticket> resolve(int ticketId, TicketResolveRequest request);
}

/// [MaintenanceTicketsRepository] on the API.
class ApiMaintenanceTicketsRepository implements MaintenanceTicketsRepository {
  ApiMaintenanceTicketsRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ClinicWithChairs>> clinics() async => [
    for (final item in _list(
      await _api.get('clinics/', query: {'with': 'chair_status'}),
    ))
      ClinicWithChairs.fromJson(item),
  ];

  @override
  Future<List<Ticket>> tickets(TicketFilter filter) async => [
    for (final item in _list(
      await _api.get(
        'tickets/',
        query: switch (filter) {
          TicketFilter.unresolved => {'unresolved': '1'},
          TicketFilter.resolved => {'status': 'resolved'},
        },
      ),
    ))
      Ticket.fromJson(item),
  ];

  @override
  Future<Ticket?> find(int ticketId) async {
    // Unresolved first: a ticket resolved between the two reads is then in the second.
    for (final filter in const [
      TicketFilter.unresolved,
      TicketFilter.resolved,
    ]) {
      for (final ticket in await tickets(filter)) {
        if (ticket.id == ticketId) return ticket;
      }
    }
    return null;
  }

  @override
  Future<ChairHistory> history(int chairId) async =>
      ChairHistory.fromJson(_map(await _api.get('chairs/$chairId/history/')));

  @override
  Future<Ticket> start(int ticketId) async =>
      Ticket.fromJson(_map(await _api.post('tickets/$ticketId/start/')));

  @override
  Future<Ticket> markExternal(int ticketId, String note) async =>
      Ticket.fromJson(
        _map(
          await _api.post(
            'tickets/$ticketId/external/',
            data: TicketExternalRequest(note: note).toJson(),
          ),
        ),
      );

  @override
  Future<Ticket> resolve(int ticketId, TicketResolveRequest request) async =>
      Ticket.fromJson(
        _map(
          await _api.post('tickets/$ticketId/resolve/', data: request.toJson()),
        ),
      );

  static Map<String, dynamic> _map(Object? body) =>
      body! as Map<String, dynamic>;

  static List<Map<String, dynamic>> _list(Object? body) => [
    for (final item in (body as List<Object?>?) ?? const <Object?>[])
      item! as Map<String, dynamic>,
  ];
}
