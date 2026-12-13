import '../../../../core/api/api_client.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/scheduling.dart';
import 'clinic_grid.dart';

/// The supervisor's day in a clinic (SV-11, US-21): the clinics, the chair × session grid
/// of a day, attendance in bulk and moving a student to another chair. Every failure is
/// thrown as an `ApiError`.
abstract class ClinicTodayRepository {
  /// `GET clinics/`: the active clinics, by number. The API has no list of a supervisor's
  /// own clinics; a clinic outside my scope answers `not_found` on [day].
  Future<List<ClinicWithChairs>> clinics();

  /// `GET clinics/{id}/today/?date=`: the distribution of clinic [clinicId] on [day], with
  /// each student's assignment and attendance.
  Future<ClinicDay> day(int clinicId, DateTime day);

  /// `POST attendance/`: every mark in one request; answers the changed assignments.
  Future<List<ChairAssignment>> markAttendance(List<AttendanceMark> marks);

  /// `POST assignments/{id}/move/`: assignment [assignmentId] to chair [chairId] of the
  /// same clinic, for its session only.
  Future<ChairAssignment> move(int assignmentId, int chairId);
}

/// [ClinicTodayRepository] on the API.
class ApiClinicTodayRepository implements ClinicTodayRepository {
  ApiClinicTodayRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ClinicWithChairs>> clinics() async => [
    for (final item in _list(await _api.get('clinics/')))
      ClinicWithChairs.fromJson(item),
  ];

  @override
  Future<ClinicDay> day(int clinicId, DateTime day) async => ClinicDay.fromJson(
    _map(
      await _api.get(
        'clinics/$clinicId/today/',
        query: {'date': isoDate(day)},
      ),
    ),
  );

  @override
  Future<List<ChairAssignment>> markAttendance(
    List<AttendanceMark> marks,
  ) async => [
    for (final item in _list(
      await _api.post(
        'attendance/',
        data: AttendanceRequest(marks: marks).toJson(),
      ),
    ))
      ChairAssignment.fromJson(item),
  ];

  @override
  Future<ChairAssignment> move(int assignmentId, int chairId) async =>
      ChairAssignment.fromJson(
        _map(
          await _api.post(
            'assignments/$assignmentId/move/',
            data: MoveRequest(chairId: chairId).toJson(),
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
