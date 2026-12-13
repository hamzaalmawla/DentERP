import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/referrals.dart';

/// Which referrals of my clinics a list shows (SV-06): those sent to them (the inbox) or
/// those sent from them (the sent list). [query] is the API's `?direction=` value.
enum ReferralDirection {
  incoming('in'),
  outgoing('out');

  const ReferralDirection(this.query);

  final String query;
}

/// A referral still running: its plan items cannot go into another referral (BR-04).
/// Rejected and completed referrals are closed.
bool isOpenReferral(ReferralStatus status) => switch (status) {
  ReferralStatus.sent ||
  ReferralStatus.accepted ||
  ReferralStatus.assigned ||
  ReferralStatus.inTreatment => true,
  _ => false,
};

/// A reject needs a reason (SV-06); blank text does not count.
bool isRejectReasonValid(String reason) => reason.trim().isNotEmpty;

/// The inbox or the sent list of my clinics (SV-06), in the server's order (newest
/// first), with the names of the clinics on each side.
class ReferralList {
  const ReferralList({
    required this.direction,
    required this.referrals,
    required this.clinics,
    this.status,
    this.busyId,
  });

  final ReferralDirection direction;
  final List<Referral> referrals;

  /// The active clinics by id, for the names.
  final Map<int, ClinicWithChairs> clinics;

  /// The status the list is filtered by on the server, or null for every status.
  final ReferralStatus? status;

  /// The referral being accepted or rejected now, while its request runs.
  final int? busyId;

  /// "number name" of clinic [id], or null when it is not in the clinics list.
  String? clinicLabel(int id) {
    final clinic = clinics[id];
    return clinic == null ? null : '${clinic.number} ${clinic.name}'.trim();
  }

  /// Only the receiving clinic decides, and only on a referral just sent.
  bool canAccept(Referral referral) =>
      direction == ReferralDirection.incoming &&
      referral.status == ReferralStatus.sent;

  bool canReject(Referral referral) => canAccept(referral);

  /// An accepted referral of my clinic is given to one of its eligible students (US-15).
  bool canAssign(Referral referral) =>
      direction == ReferralDirection.incoming &&
      referral.status == ReferralStatus.accepted;

  ReferralList withStatus(ReferralStatus? status) => ReferralList(
    direction: direction,
    referrals: referrals,
    clinics: clinics,
    status: status,
    busyId: busyId,
  );

  ReferralList withBusy(int? referralId) => ReferralList(
    direction: direction,
    referrals: referrals,
    clinics: clinics,
    status: status,
    busyId: referralId,
  );
}

/// Builds the list from GET /referrals/ and GET /clinics/.
ReferralList buildReferralList({
  required ReferralDirection direction,
  required List<Referral> referrals,
  required List<ClinicWithChairs> clinics,
  ReferralStatus? status,
}) => ReferralList(
  direction: direction,
  referrals: List.unmodifiable(referrals),
  clinics: Map.unmodifiable({for (final c in clinics) c.id: c}),
  status: status,
);

/// The API's code for a reject without a reason; the app uses it for the same check.
const reasonRequired = 'reason_required';

/// The API's code for an action the referral's status no longer allows (another
/// supervisor was quicker).
const referralStatusCode = 'referral_status';

/// The API's code for a student who may not take this referral (BR-05).
const studentNotEligible = 'student_not_eligible';
