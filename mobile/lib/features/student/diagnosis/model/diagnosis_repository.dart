import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_error.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/media.dart';
import '../../../../shared/models/patients.dart';

/// A supervisor of the diagnosis' clinic, to choose who reviews it (ST-06).
class ClinicSupervisor {
  const ClinicSupervisor({required this.id, required this.name});

  final int id;
  final String name;
}

/// The student's diagnoses (ST-05, ST-06). Every failure is thrown as an `ApiError`.
abstract class DiagnosisRepository {
  /// The diagnosis in progress of my patient [patientId]; a new one is started when there
  /// is none.
  Future<Diagnosis> open(int patientId);

  /// One of my diagnoses with every F1 section.
  Future<Diagnosis> diagnosis(int id);

  /// The patient's record, for the name and the medical alerts.
  Future<PatientRecord> patient(int id);

  /// Saves the sections in [changes] on the server's draft.
  Future<Diagnosis> save(int id, DraftUpdateRequest changes);

  /// Sends the saved diagnosis to supervisor [supervisorId].
  Future<Diagnosis> submit(int id, int supervisorId);

  /// The supervisors of clinic [clinicId] the diagnosis can be sent to, or null while the
  /// API has no endpoint that lists them for a student.
  Future<List<ClinicSupervisor>?> supervisors(int clinicId);

  /// The short-lived links of an uploaded X-ray.
  Future<MediaLinks> media(int id);
}

/// [DiagnosisRepository] on the API.
class ApiDiagnosisRepository implements DiagnosisRepository {
  ApiDiagnosisRepository(this._api);

  /// The refusal that names the patient's diagnosis in progress (BR-02).
  static const inProgress = 'diagnosis_in_progress';

  final ApiClient _api;

  @override
  Future<Diagnosis> open(int patientId) async {
    try {
      return _diagnosis(
        await _api.post(
          'diagnoses/',
          data: CreateDiagnosisRequest(patientId: patientId).toJson(),
        ),
      );
    } on ApiError catch (error) {
      final existing = error.details['diagnosis_id'];
      if (error.code != inProgress || existing is! int) rethrow;
      return diagnosis(existing);
    }
  }

  @override
  Future<Diagnosis> diagnosis(int id) async =>
      _diagnosis(await _api.get('diagnoses/$id/'));

  @override
  Future<PatientRecord> patient(int id) async => PatientRecord.fromJson(
    (await _api.get('patients/$id/'))! as Map<String, dynamic>,
  );

  @override
  Future<Diagnosis> save(int id, DraftUpdateRequest changes) async =>
      _diagnosis(await _api.patch('diagnoses/$id/', data: changes.toJson()));

  @override
  Future<Diagnosis> submit(int id, int supervisorId) async => _diagnosis(
    await _api.post(
      'diagnoses/$id/submit/',
      data: SubmitDiagnosisRequest(supervisorId: supervisorId).toJson(),
    ),
  );

  /// The API has no list of a clinic's supervisors that a student may read yet, so the
  /// review step says so instead of showing an empty list.
  @override
  Future<List<ClinicSupervisor>?> supervisors(int clinicId) async => null;

  @override
  Future<MediaLinks> media(int id) async => MediaLinks.fromJson(
    (await _api.get('media/$id/'))! as Map<String, dynamic>,
  );

  static Diagnosis _diagnosis(Object? body) =>
      Diagnosis.fromJson(body! as Map<String, dynamic>);
}
