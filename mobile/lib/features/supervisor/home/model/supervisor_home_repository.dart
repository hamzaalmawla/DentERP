import '../../../../core/api/api_client.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/referrals.dart';
import '../../../../shared/models/scheduling.dart';
import '../../../../shared/models/workcards.dart';

/// The lists the supervisor home is built from (SV-02 has no endpoint of its own; each
/// list comes from an endpoint tested under its own requirement). Every failure is thrown
/// as an `ApiError`.
abstract class SupervisorHomeRepository {
  /// `GET approvals/`: the diagnoses and steps waiting for me (SV-04, SV-07).
  Future<List<ApprovalItem>> approvals();

  /// `GET schedule/`: today's distribution of my clinics (a supervisor gets their clinics
  /// for the one day).
  Future<List<ScheduleEntry>> todaySchedule();

  /// `GET referrals/?direction=in&status=sent`: referrals sent to my clinics, not yet
  /// accepted or rejected (SV-06).
  Future<List<Referral>> newReferrals();

  /// `GET diagnosis-queue/`: patients waiting in my diagnosis clinics (SV-03).
  Future<List<QueueEntry>> diagnosisQueue();

  /// `GET diagnoses/to-refer/`: approved diagnoses with plan items not referred yet (SV-05).
  Future<List<DiagnosisToRefer>> diagnosesToRefer();

  /// `GET cases/to-complete/`: cases whose steps are all approved, to confirm (SV-08).
  Future<List<CaseToComplete>> casesToComplete();
}

/// [SupervisorHomeRepository] on the API.
class ApiSupervisorHomeRepository implements SupervisorHomeRepository {
  ApiSupervisorHomeRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ApprovalItem>> approvals() async =>
      _list(await _api.get('approvals/'), ApprovalItem.fromJson);

  @override
  Future<List<ScheduleEntry>> todaySchedule() async =>
      _list(await _api.get('schedule/'), ScheduleEntry.fromJson);

  @override
  Future<List<Referral>> newReferrals() async => _list(
    await _api.get(
      'referrals/',
      query: const {'direction': 'in', 'status': 'sent'},
    ),
    Referral.fromJson,
  );

  @override
  Future<List<QueueEntry>> diagnosisQueue() async =>
      _list(await _api.get('diagnosis-queue/'), QueueEntry.fromJson);

  @override
  Future<List<DiagnosisToRefer>> diagnosesToRefer() async =>
      _list(await _api.get('diagnoses/to-refer/'), DiagnosisToRefer.fromJson);

  @override
  Future<List<CaseToComplete>> casesToComplete() async =>
      _list(await _api.get('cases/to-complete/'), CaseToComplete.fromJson);

  static List<T> _list<T>(
    Object? body,
    T Function(Map<String, dynamic>) fromJson,
  ) => [
    for (final item in (body as List<Object?>?) ?? const <Object?>[])
      fromJson(item! as Map<String, dynamic>),
  ];
}
