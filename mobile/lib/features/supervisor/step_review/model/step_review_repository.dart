import '../../../../core/api/api_client.dart';
import '../../../../shared/models/media.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/workcards.dart';

/// The supervisor's step review (SV-07, SV-08): reading a case and its steps, grading and
/// approving or returning a step, and confirming the case complete. Every failure is thrown
/// as an `ApiError`.
abstract class StepReviewRepository {
  /// `GET cases/to-complete/`: the open cases of my clinics and courses whose steps are all
  /// approved, the one waiting longest first (SV-08).
  Future<List<CaseToComplete>> casesToComplete();

  /// `GET cases/{id}/`: the case with its steps in order and `ready_to_complete`.
  Future<CaseDetail> caseDetail(int caseId);

  /// `GET patients/{id}/`: the patient's details and medical alerts.
  Future<PatientRecord> patient(int id);

  /// `GET media/{id}/`: a step photo or X-ray with its signed links (valid ten minutes).
  Future<MediaLinks> media(int id);

  /// `POST steps/{id}/approve/`: grades and locks the step (US-07).
  Future<CaseStep> approve(int stepId, StepApproveRequest request);

  /// `POST steps/{id}/return/`: sends the step back to the student with [comment] (US-07).
  Future<CaseStep> returnToStudent(int stepId, String comment);

  /// `POST steps/{id}/xrays/`: adds the X-ray [mediaId], next to the student's files (SV-16).
  /// Adding it again changes nothing.
  Future<CaseStep> addXray(int stepId, int mediaId);

  /// `POST cases/{id}/complete/`: completes the case and closes its referral (US-16).
  Future<CaseDetail> complete(int caseId);
}

/// [StepReviewRepository] on the API.
class ApiStepReviewRepository implements StepReviewRepository {
  ApiStepReviewRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<CaseToComplete>> casesToComplete() async => [
    for (final item in await _api.get('cases/to-complete/') as List<Object?>)
      CaseToComplete.fromJson(_map(item)),
  ];

  @override
  Future<CaseDetail> caseDetail(int caseId) async =>
      CaseDetail.fromJson(_map(await _api.get('cases/$caseId/')));

  @override
  Future<PatientRecord> patient(int id) async =>
      PatientRecord.fromJson(_map(await _api.get('patients/$id/')));

  @override
  Future<MediaLinks> media(int id) async =>
      MediaLinks.fromJson(_map(await _api.get('media/$id/')));

  @override
  Future<CaseStep> approve(int stepId, StepApproveRequest request) async =>
      CaseStep.fromJson(
        _map(await _api.post('steps/$stepId/approve/', data: request.toJson())),
      );

  @override
  Future<CaseStep> returnToStudent(int stepId, String comment) async =>
      CaseStep.fromJson(
        _map(
          await _api.post(
            'steps/$stepId/return/',
            data: StepReturnRequest(comment: comment).toJson(),
          ),
        ),
      );

  @override
  Future<CaseStep> addXray(int stepId, int mediaId) async => CaseStep.fromJson(
    _map(
      await _api.post(
        'steps/$stepId/xrays/',
        data: StepXraysRequest(mediaIds: [mediaId]).toJson(),
      ),
    ),
  );

  @override
  Future<CaseDetail> complete(int caseId) async =>
      CaseDetail.fromJson(_map(await _api.post('cases/$caseId/complete/')));

  static Map<String, dynamic> _map(Object? body) =>
      body! as Map<String, dynamic>;
}
