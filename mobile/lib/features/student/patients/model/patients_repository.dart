import '../../../../core/api/api_client.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/media.dart';
import '../../../../shared/models/pagination.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/referrals.dart';
import 'patient_file.dart';

/// The student's patients. Every failure is thrown as an `ApiError`.
abstract class PatientsRepository {
  /// One page of the patients assigned to me (`GET patients/`), newest first, each with
  /// its medical alerts. [search] matches the file number, national ID, name or phone.
  Future<Paginated<PatientRow>> myPatients({int page = 1, String? search});

  /// The record of one of my patients with their diagnoses, referrals and media; a patient
  /// outside my scope is `not_found`.
  Future<PatientFile> patientFile(int id);

  /// `GET media/{id}/`: a photo or X-ray with its signed links (valid ten minutes).
  Future<MediaLinks> mediaLinks(int mediaId);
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

  @override
  Future<PatientFile> patientFile(int id) async {
    final [record, diagnoses, referrals, media] = await Future.wait([
      _api.get('patients/$id/'),
      _api.get('patients/$id/diagnoses/'),
      _api.get('patients/$id/referrals/'),
      _api.get('patients/$id/media/'),
    ]);
    return PatientFile(
      record: PatientRecord.fromJson(record! as Map<String, dynamic>),
      diagnoses: _list(diagnoses, Diagnosis.fromJson),
      referrals: _list(referrals, Referral.fromJson),
      media: _list(media, Media.fromJson),
    );
  }

  @override
  Future<MediaLinks> mediaLinks(int mediaId) async =>
      MediaLinks.fromJson((await _api.get('media/$mediaId/'))! as Map<String, dynamic>);

  static List<T> _list<T>(Object? body, T Function(Map<String, dynamic>) fromJson) => [
    for (final item in body! as List<dynamic>) fromJson(item as Map<String, dynamic>),
  ];
}
