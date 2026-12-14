import '../../../../core/api/api_client.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/maintenance.dart';

/// The technician's clinics and chairs (MT-02, MT-07, MT-08): the clinics with their chairs
/// in and out of service, the open tickets, a chair's history, and setting a chair in or
/// out of service. Every failure is thrown as an `ApiError`.
abstract class MaintenanceChairsRepository {
  /// `GET clinics/?with=chair_status`: the active clinics with their chairs, each chair's
  /// status, and the counts in and out of service.
  Future<List<ClinicWithChairs>> clinics();

  /// `GET tickets/?unresolved=1`: every ticket not resolved yet, oldest first.
  Future<List<Ticket>> openTickets();

  /// `GET chairs/{id}/history/`: chair [chairId]'s status, its rounds and its tickets with
  /// every move, newest first.
  Future<ChairHistory> history(int chairId);

  /// `POST chairs/{id}/status/`: puts chair [chairId] in or out of service with [reason].
  Future<ChairStatusResult> setStatus(
    int chairId,
    ChairStatus status,
    String reason,
  );
}

/// [MaintenanceChairsRepository] on the API.
class ApiMaintenanceChairsRepository implements MaintenanceChairsRepository {
  ApiMaintenanceChairsRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ClinicWithChairs>> clinics() async => [
    for (final item in _list(
      await _api.get('clinics/', query: {'with': 'chair_status'}),
    ))
      ClinicWithChairs.fromJson(item),
  ];

  @override
  Future<List<Ticket>> openTickets() async => [
    for (final item in _list(
      await _api.get('tickets/', query: {'unresolved': '1'}),
    ))
      Ticket.fromJson(item),
  ];

  @override
  Future<ChairHistory> history(int chairId) async =>
      ChairHistory.fromJson(_map(await _api.get('chairs/$chairId/history/')));

  @override
  Future<ChairStatusResult> setStatus(
    int chairId,
    ChairStatus status,
    String reason,
  ) async => ChairStatusResult.fromJson(
    _map(
      await _api.post(
        'chairs/$chairId/status/',
        data: ChairStatusRequest(status: status, reason: reason).toJson(),
      ),
    ),
  );

  static Map<String, dynamic> _map(Object? body) =>
      body! as Map<String, dynamic>;

  static List<Map<String, dynamic>> _list(Object? body) => [
    for (final item in (body as List<Object?>?) ?? const <Object?>[])
      item! as Map<String, dynamic>,
  ];
}
