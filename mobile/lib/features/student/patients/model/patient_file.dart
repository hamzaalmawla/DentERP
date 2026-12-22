import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/media.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/referrals.dart';

/// Everything the patient record screen shows (ST-04): the record of `GET patients/{id}/`
/// (details, alerts, active assignments) and the patient's diagnoses with their plan,
/// referrals and media.
/// Each list is newest first.
class PatientFile {
  const PatientFile({
    required this.record,
    required this.diagnoses,
    required this.referrals,
    required this.media,
  });

  final PatientRecord record;

  /// The approved ones and my own, each with its plan items and their status.
  final List<Diagnosis> diagnoses;
  final List<Referral> referrals;

  /// The photos and X-rays, without links: `PatientsRepository.mediaLinks` gives them.
  final List<Media> media;
}
