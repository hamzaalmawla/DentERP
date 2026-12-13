import '../../../../core/api/api_client.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/pagination.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/scheduling.dart';

/// Moving a patient to another student (SV-09, US-17): finding the patient, their active
/// assignments, the students of a clinic I supervise and the transfer itself. Every
/// failure is thrown as an `ApiError`.
abstract class TransferRepository {
  /// `GET patients/?search=`: the first page of the patients in my scope (my diagnosis
  /// clinics' queues and my students' patients), newest first. [search] matches the file
  /// number, national ID, name or phone.
  Future<List<PatientRow>> patients({String? search});

  /// `GET patients/{id}/`: the patient with their alerts and active assignments.
  Future<PatientRecord> patient(int id);

  /// `GET clinics/`: the active clinics, for choosing where the new student works.
  Future<List<ClinicWithChairs>> clinics();

  /// `GET clinics/{id}/seatable-students/`: the students enrolled this term in a course
  /// run in clinic [clinicId] (the server accepts only students in my courses or clinics),
  /// searched by name or university ID with [search]. A clinic I do not supervise is
  /// `not_found`.
  Future<List<SeatableStudent>> students(int clinicId, {String? search});

  /// `POST patients/{id}/transfer/`: ends the old student's assignments and moves the
  /// open cases and the diagnosis in progress to [request]'s student.
  Future<Transfer> transfer(int patientId, TransferRequest request);
}

/// [TransferRepository] on the API.
class ApiTransferRepository implements TransferRepository {
  ApiTransferRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<PatientRow>> patients({String? search}) async {
    final text = search?.trim() ?? '';
    final body = await _api.get(
      'patients/',
      query: text.isEmpty ? null : {'search': text},
    );
    return Paginated<PatientRow>.fromJson(
      body! as Map<String, dynamic>,
      (json) => PatientRow.fromJson(json! as Map<String, dynamic>),
    ).results;
  }

  @override
  Future<PatientRecord> patient(int id) async =>
      PatientRecord.fromJson(_map(await _api.get('patients/$id/')));

  @override
  Future<List<ClinicWithChairs>> clinics() async =>
      _list(await _api.get('clinics/'), ClinicWithChairs.fromJson);

  @override
  Future<List<SeatableStudent>> students(int clinicId, {String? search}) async {
    final q = search?.trim() ?? '';
    final students = _list(
      await _api.get(
        'clinics/$clinicId/seatable-students/',
        query: q.isEmpty ? null : {'q': q},
      ),
      SeatableStudent.fromJson,
    );
    // A search also finds students outside the clinic's courses; they are not in my scope.
    return [
      for (final student in students)
        if (student.inClinicCourse) student,
    ];
  }

  @override
  Future<Transfer> transfer(int patientId, TransferRequest request) async =>
      Transfer.fromJson(
        _map(
          await _api.post(
            'patients/$patientId/transfer/',
            data: request.toJson(),
          ),
        ),
      );

  static Map<String, dynamic> _map(Object? body) =>
      body! as Map<String, dynamic>;

  static List<T> _list<T>(
    Object? body,
    T Function(Map<String, dynamic>) fromJson,
  ) => [
    for (final item in (body as List<Object?>?) ?? const <Object?>[])
      fromJson(item! as Map<String, dynamic>),
  ];
}
