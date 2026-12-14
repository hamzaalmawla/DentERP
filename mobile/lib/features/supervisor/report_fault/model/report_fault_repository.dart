import '../../../../core/api/api_client.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/maintenance.dart';

/// Report a chair fault (SV-13): the clinics with their chairs, and the report that opens a
/// ticket. Every failure is thrown as an `ApiError`.
abstract class ReportFaultRepository {
  /// `GET clinics/?with=chair_status`: the active clinics with their active chairs. The API
  /// has no list of a supervisor's own clinics; a chair of a clinic outside my scope
  /// answers `not_found` on [report].
  Future<List<ClinicWithChairs>> clinics();

  /// `POST tickets/`: reports the fault and opens a ticket. A blocking category takes the
  /// chair out of service; the technicians are told.
  Future<Ticket> report(TicketCreateRequest request);
}

/// [ReportFaultRepository] on the API.
class ApiReportFaultRepository implements ReportFaultRepository {
  ApiReportFaultRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ClinicWithChairs>> clinics() async => [
    for (final item
        in (await _api.get('clinics/', query: {'with': 'chair_status'})
                as List<Object?>?) ??
            const <Object?>[])
      ClinicWithChairs.fromJson(item! as Map<String, dynamic>),
  ];

  @override
  Future<Ticket> report(TicketCreateRequest request) async => Ticket.fromJson(
    (await _api.post('tickets/', data: request.toJson()))!
        as Map<String, dynamic>,
  );
}
