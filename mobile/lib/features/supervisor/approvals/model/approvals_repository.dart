import '../../../../core/api/api_client.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/media.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/workcards.dart';

/// The supervisor's approvals (SV-04): the queue, and reading, approving and returning a
/// diagnosis. Every failure is thrown as an `ApiError`.
abstract class ApprovalsRepository {
  /// `GET approvals/`: the diagnoses and steps waiting for me, oldest first.
  Future<List<ApprovalItem>> queue();

  /// `GET diagnoses/to-refer/`: the approved diagnoses of my clinics with plan items not
  /// referred yet, oldest approval first (SV-05).
  Future<List<DiagnosisToRefer>> diagnosesToRefer();

  /// `GET clinics/`: the active clinics, for the clinic names of the filter.
  Future<List<ClinicWithChairs>> clinics();

  /// `GET diagnoses/{id}/`: a diagnosis with all its F1 sections.
  Future<Diagnosis> diagnosis(int id);

  /// `GET patients/{id}/`: the patient's details and medical alerts.
  Future<PatientRecord> patient(int id);

  /// `GET media/{id}/`: an X-ray with its signed links (valid ten minutes).
  Future<MediaLinks> media(int id);

  /// `POST diagnoses/{id}/approve/`: locks the diagnosis (US-13).
  Future<Diagnosis> approve(int id);

  /// `POST diagnoses/{id}/return/`: sends it back to the student with [comment] (US-13).
  Future<Diagnosis> returnToStudent(int id, String comment);

  /// `POST diagnoses/{id}/xrays/`: adds the X-ray [mediaId], next to the student's (SV-16).
  /// Adding it again changes nothing.
  Future<Diagnosis> addXray(int id, int mediaId);
}

/// [ApprovalsRepository] on the API.
class ApiApprovalsRepository implements ApprovalsRepository {
  ApiApprovalsRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ApprovalItem>> queue() async =>
      _list(await _api.get('approvals/'), ApprovalItem.fromJson);

  @override
  Future<List<DiagnosisToRefer>> diagnosesToRefer() async =>
      _list(await _api.get('diagnoses/to-refer/'), DiagnosisToRefer.fromJson);

  @override
  Future<List<ClinicWithChairs>> clinics() async =>
      _list(await _api.get('clinics/'), ClinicWithChairs.fromJson);

  @override
  Future<Diagnosis> diagnosis(int id) async =>
      Diagnosis.fromJson(_map(await _api.get('diagnoses/$id/')));

  @override
  Future<PatientRecord> patient(int id) async =>
      PatientRecord.fromJson(_map(await _api.get('patients/$id/')));

  @override
  Future<MediaLinks> media(int id) async =>
      MediaLinks.fromJson(_map(await _api.get('media/$id/')));

  @override
  Future<Diagnosis> approve(int id) async =>
      Diagnosis.fromJson(_map(await _api.post('diagnoses/$id/approve/')));

  @override
  Future<Diagnosis> returnToStudent(int id, String comment) async =>
      Diagnosis.fromJson(
        _map(
          await _api.post(
            'diagnoses/$id/return/',
            data: ReturnDiagnosisRequest(comment: comment).toJson(),
          ),
        ),
      );

  @override
  Future<Diagnosis> addXray(int id, int mediaId) async => Diagnosis.fromJson(
    _map(
      await _api.post(
        'diagnoses/$id/xrays/',
        data: AddXraysRequest(mediaIds: [mediaId]).toJson(),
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
