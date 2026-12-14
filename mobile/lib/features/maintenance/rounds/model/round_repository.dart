import '../../../../core/api/api_client.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/maintenance.dart';

/// A technician's morning or afternoon round (MT-03, MT-04, US-18): the clinics with their
/// chairs, and the round itself. Every failure is thrown as an `ApiError`.
abstract class MaintenanceRoundRepository {
  /// `GET clinics/?with=chair_status`: the active clinics with their active chairs.
  Future<List<ClinicWithChairs>> clinics();

  /// `POST rounds/`: every chair of the clinic against every checklist item in one call;
  /// only the failed checks are sent, each opening a ticket. A second round for the same
  /// clinic, kind and day answers `round_exists` (409).
  Future<Round> submit(RoundCreateRequest request);
}

/// [MaintenanceRoundRepository] on the API.
class ApiMaintenanceRoundRepository implements MaintenanceRoundRepository {
  ApiMaintenanceRoundRepository(this._api);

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
  Future<Round> submit(RoundCreateRequest request) async => Round.fromJson(
    (await _api.post('rounds/', data: request.toJson()))!
        as Map<String, dynamic>,
  );
}
