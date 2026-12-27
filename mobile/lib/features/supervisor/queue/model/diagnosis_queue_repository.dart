import '../../../../core/api/api_client.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/scheduling.dart';

/// The supervisor's diagnosis queue (SV-03, US-10): the patients waiting in my diagnosis
/// clinics, the students I may give one to, and the assignment. Every failure is thrown
/// as an `ApiError`.
abstract class DiagnosisQueueRepository {
  /// `GET diagnosis-queue/`: the waiting entries of my diagnosis clinics, oldest first.
  Future<List<QueueEntry>> queue();

  /// `GET clinics/`: the active clinics, for the clinic names of the filter.
  Future<List<ClinicWithChairs>> clinics();

  /// `GET clinics/{id}/seatable-students/`: the students enrolled this term in a course
  /// run in clinic [clinicId] (the only ones the server accepts, BR-05), searched by name
  /// or university ID with [search].
  Future<List<SeatableStudent>> eligibleStudents(
    int clinicId, {
    String? search,
  });

  /// `POST diagnosis-queue/{id}/assign/`: gives the patient of entry [entryId] to
  /// student [studentId]; the patient then appears in the student's patients.
  Future<QueueEntry> assign(int entryId, int studentId);

  /// `POST diagnosis-queue/{id}/cancel/`: takes the patient of entry [entryId], who left
  /// before being seen, out of the queue with a [reason] (DB-20).
  Future<QueueEntry> cancel(int entryId, String reason);
}

/// [DiagnosisQueueRepository] on the API.
class ApiDiagnosisQueueRepository implements DiagnosisQueueRepository {
  ApiDiagnosisQueueRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<QueueEntry>> queue() async =>
      _list(await _api.get('diagnosis-queue/'), QueueEntry.fromJson);

  @override
  Future<List<ClinicWithChairs>> clinics() async =>
      _list(await _api.get('clinics/'), ClinicWithChairs.fromJson);

  @override
  Future<List<SeatableStudent>> eligibleStudents(
    int clinicId, {
    String? search,
  }) async {
    final q = search?.trim() ?? '';
    final students = _list(
      await _api.get(
        'clinics/$clinicId/seatable-students/',
        query: q.isEmpty ? null : {'q': q},
      ),
      SeatableStudent.fromJson,
    );
    // A search also finds students outside the clinic's courses; they cannot be assigned.
    return [
      for (final student in students)
        if (student.inClinicCourse) student,
    ];
  }

  @override
  Future<QueueEntry> assign(int entryId, int studentId) async =>
      QueueEntry.fromJson(
        _map(
          await _api.post(
            'diagnosis-queue/$entryId/assign/',
            data: AssignRequest(studentId: studentId).toJson(),
          ),
        ),
      );

  @override
  Future<QueueEntry> cancel(int entryId, String reason) async =>
      QueueEntry.fromJson(
        _map(
          await _api.post(
            'diagnosis-queue/$entryId/cancel/',
            data: CancelQueueEntryRequest(reason: reason).toJson(),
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
