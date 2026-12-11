import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/media.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/referrals.dart';

/// Everything the patient record screen shows (ST-04): the record of `GET patients/{id}/`
/// (details, alerts, active assignments) and the patient's diagnoses with their plan,
/// referrals and media.
///
/// A list is null while the API has no endpoint that sends it for a student: the screen
/// then says the section is not available yet, instead of showing an empty list.
class PatientFile {
  const PatientFile({required this.record, this.diagnoses, this.referrals, this.media});

  final PatientRecord record;

  /// Newest first; each carries its plan items and their status.
  final List<Diagnosis>? diagnoses;
  final List<Referral>? referrals;
  final List<Media>? media;
}
