import '../../../../core/api/api_client.dart';
import '../../../../shared/models/pagination.dart';
import '../../../../shared/models/patients.dart';
import 'patient_file.dart';

/// The student's patients. Every failure is thrown as an `ApiError`.
abstract class PatientsRepository {
  /// One page of the patients assigned to me (`GET patients/`), newest first, each with
  /// its medical alerts. [search] matches the file number, national ID, name or phone.
  Future<Paginated<PatientRow>> myPatients({int page = 1, String? search});

  /// The record of one of my patients; a patient outside my scope is `not_found`.
  Future<PatientFile> patientFile(int id);
}

/// [PatientsRepository] on the API.
class ApiPatientsRepository implements PatientsRepository {
  ApiPatientsRepository(this._api);

  final ApiClient _api;

  @override
  Future<Paginated<PatientRow>> myPatients({int page = 1, String? search}) async {
    final text = search?.trim() ?? '';
    final body = await _api.get(
      'patients/',
      query: <String, Object?>{'page': page, if (text.isNotEmpty) 'search': text},
    );
    return Paginated<PatientRow>.fromJson(
      body! as Map<String, dynamic>,
      (json) => PatientRow.fromJson(json! as Map<String, dynamic>),
    );
  }

  /// The API sends the details, alerts and assignments only; it has no endpoint yet that
  /// lists a patient's diagnoses, referrals or media for a student, so those stay null.
  @override
  Future<PatientFile> patientFile(int id) async {
    final body = await _api.get('patients/$id/');
    return PatientFile(record: PatientRecord.fromJson(body! as Map<String, dynamic>));
  }
}
