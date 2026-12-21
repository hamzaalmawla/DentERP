import '../../../../core/api/api_client.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/workcards.dart';

/// A case of the student and its steps (ST-08, ST-09). Every failure is thrown as an
/// `ApiError`.
abstract class CasesRepository {
  /// `GET cases/{id}/`: the case with its steps.
  Future<CaseDetail> caseDetail(int caseId);

  /// `GET patients/{id}/`: the patient's details and medical alerts. `not_found` once the
  /// student is no longer assigned to them (the case is complete, or was transferred).
  Future<PatientRecord> patient(int id);

  /// `POST steps/{id}/submit/`: sends a pending or returned step for approval (US-06).
  Future<CaseStep> submitStep(int stepId, StepSubmitRequest request);
}

/// [CasesRepository] on the API.
class ApiCasesRepository implements CasesRepository {
  ApiCasesRepository(this._api);

  final ApiClient _api;

  @override
  Future<CaseDetail> caseDetail(int caseId) async =>
      CaseDetail.fromJson(_map(await _api.get('cases/$caseId/')));

  @override
  Future<PatientRecord> patient(int id) async =>
      PatientRecord.fromJson(_map(await _api.get('patients/$id/')));

  @override
  Future<CaseStep> submitStep(int stepId, StepSubmitRequest request) async =>
      CaseStep.fromJson(
        _map(await _api.post('steps/$stepId/submit/', data: request.toJson())),
      );

  static Map<String, dynamic> _map(Object? body) =>
      body! as Map<String, dynamic>;
}
