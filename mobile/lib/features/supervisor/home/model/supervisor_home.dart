import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/referrals.dart';
import '../../../../shared/models/scheduling.dart';
import '../../../../shared/models/workcards.dart';

/// One of my clinics on today's distribution: how many sessions, students and marks it has.
class ClinicToday {
  const ClinicToday({
    required this.clinicId,
    required this.clinicNumber,
    required this.clinicNameAr,
    required this.clinicNameEn,
    required this.sessions,
    required this.students,
    required this.present,
    required this.absent,
  });

  final int clinicId;
  final String clinicNumber;
  final String clinicNameAr;
  final String clinicNameEn;

  /// The sessions with at least one student planned.
  final int sessions;

  /// The students planned in the clinic today (a student in two sessions counts once).
  final int students;

  /// Planned places marked present and absent; the rest are not marked yet.
  final int present;
  final int absent;

  /// The clinic name in the app language, falling back to the other language.
  String clinicName(String languageCode) {
    final first = (languageCode == 'en' ? clinicNameEn : clinicNameAr).trim();
    final other = (languageCode == 'en' ? clinicNameAr : clinicNameEn).trim();
    return first.isNotEmpty ? first : other;
  }
}

/// The supervisor home (SV-02): approvals waiting by type, finished cases to confirm, my clinics
/// today, approved diagnoses still to refer, new referrals and patients waiting for diagnosis.
class SupervisorHome {
  const SupervisorHome({
    required this.diagnosesWaiting,
    required this.stepsWaiting,
    required this.casesToComplete,
    required this.clinicsToday,
    required this.toRefer,
    required this.newReferrals,
    required this.patientsWaiting,
  });

  final int diagnosesWaiting;
  final int stepsWaiting;

  /// Cases whose steps are all approved, waiting to be confirmed (SV-08).
  final int casesToComplete;

  /// My clinics with students planned today, by clinic number.
  final List<ClinicToday> clinicsToday;

  /// Approved diagnoses with plan items not referred yet (SV-05).
  final int toRefer;

  /// Referrals sent to my clinics and not yet accepted or rejected.
  final int newReferrals;

  /// Patients waiting in my diagnosis clinics.
  final int patientsWaiting;

  int get approvalsWaiting => diagnosesWaiting + stepsWaiting;

  /// Nothing waits for the supervisor and no clinic of theirs is planned today.
  bool get isEmpty =>
      approvalsWaiting == 0 &&
      casesToComplete == 0 &&
      clinicsToday.isEmpty &&
      toRefer == 0 &&
      newReferrals == 0 &&
      patientsWaiting == 0;
}

/// Builds the home from the six lists the API sends. Only waiting queue entries and
/// referrals still `sent` count, whatever the server included.
SupervisorHome buildSupervisorHome({
  required List<ApprovalItem> approvals,
  required List<ScheduleEntry> schedule,
  required List<Referral> referrals,
  required List<QueueEntry> queue,
  required List<DiagnosisToRefer> toRefer,
  required List<CaseToComplete> casesToComplete,
}) {
  return SupervisorHome(
    diagnosesWaiting: approvals
        .where((a) => a.type == ApprovalItemType.diagnosis)
        .length,
    stepsWaiting: approvals
        .where((a) => a.type == ApprovalItemType.step)
        .length,
    casesToComplete: casesToComplete.length,
    clinicsToday: _clinicsToday(schedule),
    toRefer: toRefer.length,
    newReferrals: referrals
        .where((r) => r.status == ReferralStatus.sent)
        .length,
    patientsWaiting: queue
        .where((q) => q.status == QueueEntryStatus.waiting)
        .length,
  );
}

List<ClinicToday> _clinicsToday(List<ScheduleEntry> schedule) {
  final byClinic = <int, List<ScheduleEntry>>{};
  for (final entry in schedule) {
    byClinic.putIfAbsent(entry.clinicId, () => <ScheduleEntry>[]).add(entry);
  }
  final clinics = [
    for (final MapEntry(key: id, value: entries) in byClinic.entries)
      ClinicToday(
        clinicId: id,
        clinicNumber: entries.first.clinicNumber,
        clinicNameAr: entries.first.clinicNameAr,
        clinicNameEn: entries.first.clinicNameEn,
        sessions: entries.map((e) => e.sessionId).toSet().length,
        students: entries.map((e) => e.studentId).toSet().length,
        present: entries.where((e) => e.present == true).length,
        absent: entries.where((e) => e.present == false).length,
      ),
  ]..sort(_byClinicNumber);
  return List.unmodifiable(clinics);
}

/// Clinic numbers in numeric order when both are numbers ("2" before "10"), else as text.
int _byClinicNumber(ClinicToday a, ClinicToday b) {
  final x = int.tryParse(a.clinicNumber);
  final y = int.tryParse(b.clinicNumber);
  final byNumber = (x != null && y != null)
      ? x.compareTo(y)
      : a.clinicNumber.compareTo(b.clinicNumber);
  return byNumber != 0 ? byNumber : a.clinicId.compareTo(b.clinicId);
}
