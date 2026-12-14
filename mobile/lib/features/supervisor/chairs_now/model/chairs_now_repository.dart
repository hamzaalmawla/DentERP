import '../../../../core/api/api_client.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/scheduling.dart';

/// Chairs now (SV-15, US-26): a clinic's chairs with their state, the students a supervisor
/// can seat, and giving or freeing a chair. Every failure is thrown as an `ApiError`.
abstract class ChairsNowRepository {
  /// `GET clinics/`: the active clinics. The API has no list of a supervisor's own
  /// clinics; a clinic outside my scope answers `not_found` on [chairsNow].
  Future<List<ClinicWithChairs>> clinics();

  /// `GET clinics/{id}/chairs/now/`: every active chair of clinic [clinicId] with its
  /// state, the students seated and since when.
  Future<ClinicNow> chairsNow(int clinicId);

  /// `GET clinics/{id}/seatable-students/?q=`: the students planned for the session
  /// running now first, then the others; with [query], a search by name or university ID.
  Future<List<SeatableStudent>> seatableStudents(int clinicId, {String? query});

  /// `POST chairs/{id}/seat/`: gives chair [chairId] to one to three students.
  Future<Occupancy> seat(int chairId, List<int> studentIds);

  /// `POST chairs/{id}/free/`: the students at chair [chairId] finished.
  Future<Occupancy> free(int chairId);
}

/// [ChairsNowRepository] on the API.
class ApiChairsNowRepository implements ChairsNowRepository {
  ApiChairsNowRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ClinicWithChairs>> clinics() async => [
    for (final item in _list(await _api.get('clinics/')))
      ClinicWithChairs.fromJson(item),
  ];

  @override
  Future<ClinicNow> chairsNow(int clinicId) async =>
      ClinicNow.fromJson(_map(await _api.get('clinics/$clinicId/chairs/now/')));

  @override
  Future<List<SeatableStudent>> seatableStudents(
    int clinicId, {
    String? query,
  }) async {
    final q = query?.trim() ?? '';
    return [
      for (final item in _list(
        await _api.get(
          'clinics/$clinicId/seatable-students/',
          query: q.isEmpty ? null : {'q': q},
        ),
      ))
        SeatableStudent.fromJson(item),
    ];
  }

  @override
  Future<Occupancy> seat(int chairId, List<int> studentIds) async =>
      Occupancy.fromJson(
        _map(
          await _api.post(
            'chairs/$chairId/seat/',
            data: SeatRequest(studentIds: studentIds).toJson(),
          ),
        ),
      );

  @override
  Future<Occupancy> free(int chairId) async =>
      Occupancy.fromJson(_map(await _api.post('chairs/$chairId/free/')));

  static Map<String, dynamic> _map(Object? body) =>
      body! as Map<String, dynamic>;

  static List<Map<String, dynamic>> _list(Object? body) => [
    for (final item in (body as List<Object?>?) ?? const <Object?>[])
      item! as Map<String, dynamic>,
  ];
}
