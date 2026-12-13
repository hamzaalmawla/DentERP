import '../../../../core/api/api_client.dart';
import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/referrals.dart';
import 'referrals.dart';

/// The supervisor's referrals (SV-05, SV-06, US-14, US-15): writing one from an approved
/// diagnosis, the inbox and sent list of my clinics, accept, reject and assign. Every
/// failure is thrown as an `ApiError`.
abstract class ReferralsRepository {
  /// `GET referrals/?direction=&status=`: the referrals to ([ReferralDirection.incoming])
  /// or from my clinics, both when [direction] is null, newest first.
  Future<List<Referral>> referrals({
    ReferralDirection? direction,
    ReferralStatus? status,
  });

  /// `GET clinics/?type=`: the active clinics, of one [type] when given.
  Future<List<ClinicWithChairs>> clinics({ClinicType? type});

  /// `GET diagnoses/{id}/`: the diagnosis with its treatment plan.
  Future<Diagnosis> diagnosis(int id);

  /// `POST referrals/`: refers plan items of an approved diagnosis to a clinic (US-14).
  Future<Referral> create(ReferralCreateRequest request);

  /// `POST referrals/{id}/accept/`.
  Future<Referral> accept(int id);

  /// `POST referrals/{id}/reject/` with the [reason].
  Future<Referral> reject(int id, String reason);

  /// `GET referrals/{id}/eligible-students/`: the students enrolled this term in a course
  /// run in the receiving clinic (BR-05), fewest completed cases first, with progress.
  Future<List<Candidate>> eligibleStudents(int id);

  /// `POST referrals/{id}/assign/`: opens the case on the student's work card (US-15).
  Future<ReferralAssigned> assign(int id, int studentId);
}

/// [ReferralsRepository] on the API.
class ApiReferralsRepository implements ReferralsRepository {
  ApiReferralsRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Referral>> referrals({
    ReferralDirection? direction,
    ReferralStatus? status,
  }) async {
    final query = <String, Object?>{
      if (direction != null) 'direction': direction.query,
      if (status != null && status != ReferralStatus.unknown)
        'status': status.json,
    };
    return _list(
      await _api.get('referrals/', query: query.isEmpty ? null : query),
      Referral.fromJson,
    );
  }

  @override
  Future<List<ClinicWithChairs>> clinics({ClinicType? type}) async => _list(
    await _api.get(
      'clinics/',
      query: type == null || type == ClinicType.unknown
          ? null
          : {'type': type.json},
    ),
    ClinicWithChairs.fromJson,
  );

  @override
  Future<Diagnosis> diagnosis(int id) async =>
      Diagnosis.fromJson(_map(await _api.get('diagnoses/$id/')));

  @override
  Future<Referral> create(ReferralCreateRequest request) async =>
      Referral.fromJson(
        _map(await _api.post('referrals/', data: request.toJson())),
      );

  @override
  Future<Referral> accept(int id) async =>
      Referral.fromJson(_map(await _api.post('referrals/$id/accept/')));

  @override
  Future<Referral> reject(int id, String reason) async => Referral.fromJson(
    _map(
      await _api.post(
        'referrals/$id/reject/',
        data: ReferralRejectRequest(reason: reason).toJson(),
      ),
    ),
  );

  @override
  Future<List<Candidate>> eligibleStudents(int id) async => _list(
    await _api.get('referrals/$id/eligible-students/'),
    Candidate.fromJson,
  );

  @override
  Future<ReferralAssigned> assign(int id, int studentId) async =>
      ReferralAssigned.fromJson(
        _map(
          await _api.post(
            'referrals/$id/assign/',
            data: ReferralAssignRequest(studentId: studentId).toJson(),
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
