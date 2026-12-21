import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/notifications.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/scheduling.dart';
import '../../../../shared/models/workcards.dart';

/// What a home item is: a diagnosis, or one step of a work card case.
enum HomeWorkKind { diagnosis, step }

/// A diagnosis or a step of mine that was returned to fix or waits for approval.
class HomeWorkItem {
  const HomeWorkItem({
    required this.kind,
    required this.id,
    required this.patientId,
    this.caseId,
    this.stepOrder,
    this.stepNameAr = '',
    this.stepNameEn = '',
    this.tooth,
    this.comment = '',
    this.at,
    this.patientName = '',
    this.patientFileNo = '',
  });

  final HomeWorkKind kind;

  /// The diagnosis ID, or the step ID.
  final int id;
  final int patientId;

  /// The case of a step (its screen opens the case); null for a diagnosis.
  final int? caseId;
  final int? stepOrder;
  final String stepNameAr;
  final String stepNameEn;
  final int? tooth;

  /// The supervisor's comment when it was returned.
  final String comment;

  /// When it was returned (returned items) or submitted (waiting items).
  final DateTime? at;

  /// Empty until the patient is known.
  final String patientName;
  final String patientFileNo;

  /// The step name in the app language, falling back to the other language.
  String stepName(String languageCode) {
    final first = (languageCode == 'en' ? stepNameEn : stepNameAr).trim();
    final other = (languageCode == 'en' ? stepNameAr : stepNameEn).trim();
    return first.isNotEmpty ? first : other;
  }

  HomeWorkItem _withPatient(Patient? patient) => patient == null
      ? this
      : HomeWorkItem(
          kind: kind,
          id: id,
          patientId: patientId,
          caseId: caseId,
          stepOrder: stepOrder,
          stepNameAr: stepNameAr,
          stepNameEn: stepNameEn,
          tooth: tooth,
          comment: comment,
          at: at,
          patientName: patient.fullName,
          patientFileNo: patient.fileNo,
        );
}

/// The student home (ST-02): today's clinic, chair and sessions; returned items to fix;
/// items waiting for approval; the latest notifications.
class StudentHome {
  const StudentHome({
    required this.today,
    required this.returned,
    required this.waiting,
    required this.notifications,
    required this.unreadCount,
  });

  /// Today's chairs and sessions, earliest first.
  final List<ScheduleEntry> today;

  /// Returned to me to fix, the oldest return first.
  final List<HomeWorkItem> returned;

  /// Sent for approval and not decided yet, the oldest first.
  final List<HomeWorkItem> waiting;

  /// The latest notifications, newest first.
  final List<AppNotification> notifications;
  final int unreadCount;

  /// The patients the returned and waiting items are about.
  Set<int> get patientIds => {
    for (final item in [...returned, ...waiting]) item.patientId,
  };

  /// Nothing today, nothing returned or waiting, and no notification.
  bool get isEmpty =>
      today.isEmpty &&
      returned.isEmpty &&
      waiting.isEmpty &&
      notifications.isEmpty;

  /// The same home with the patient names of [patients] on its items.
  StudentHome withPatients(Map<int, Patient> patients) => StudentHome(
    today: today,
    returned: List.unmodifiable([
      for (final item in returned) item._withPatient(patients[item.patientId]),
    ]),
    waiting: List.unmodifiable([
      for (final item in waiting) item._withPatient(patients[item.patientId]),
    ]),
    notifications: notifications,
    unreadCount: unreadCount,
  );
}

/// How many notifications the home shows.
const homeNotificationsShown = 5;

/// The diagnoses the home must check, newest notification first, each once. No endpoint
/// lists a student's diagnoses, so the home finds them from "diagnosis returned"
/// notifications and reads each one's current status (KNOWN_GAPS ST-02).
List<int> returnedDiagnosisIds(List<AppNotification> notifications) => [
  ...{
    for (final n in notifications)
      if (n.type == 'diagnosis_returned' && n.target?.kind == 'diagnosis')
        n.target!.objectId,
  },
];

/// Builds the home from what the API sent. [today] is the phone's date; [diagnoses] are
/// the ones [returnedDiagnosisIds] found, as they are now.
StudentHome buildStudentHome({
  required List<ScheduleEntry> schedule,
  required List<WorkCardDetail> cards,
  required List<Diagnosis> diagnoses,
  required NotificationPage notifications,
  required DateTime today,
}) {
  final returned = <HomeWorkItem>[];
  final waiting = <HomeWorkItem>[];
  for (final d in diagnoses) {
    switch (d.status) {
      case DiagnosisStatus.returned:
        returned.add(
          _diagnosisItem(d, comment: d.returnComment, at: d.returnedAt),
        );
      case DiagnosisStatus.submitted:
        waiting.add(_diagnosisItem(d, at: d.submittedAt));
      default:
        break;
    }
  }
  for (final detail in cards) {
    for (final c in detail.cases) {
      if (c.caseRecord.status != CaseStatus.open) continue;
      for (final step in c.steps) {
        switch (step.status) {
          case StepStatus.returned:
            returned.add(
              _stepItem(
                c.caseRecord,
                step,
                comment: step.comment,
                at: step.returnedAt,
              ),
            );
          case StepStatus.submitted:
            waiting.add(_stepItem(c.caseRecord, step, at: step.submittedAt));
          default:
            break;
        }
      }
    }
  }
  return StudentHome(
    today: List.unmodifiable(
      schedule.where((e) => _sameDay(e.day, today)).toList()
        ..sort(_bySessionTime),
    ),
    returned: List.unmodifiable(returned..sort(_oldestFirst)),
    waiting: List.unmodifiable(waiting..sort(_oldestFirst)),
    notifications: List.unmodifiable(
      notifications.results.take(homeNotificationsShown),
    ),
    unreadCount: notifications.unreadCount,
  );
}

HomeWorkItem _diagnosisItem(Diagnosis d, {String comment = '', DateTime? at}) =>
    HomeWorkItem(
      kind: HomeWorkKind.diagnosis,
      id: d.id,
      patientId: d.patientId,
      comment: comment,
      at: at,
    );

HomeWorkItem _stepItem(
  Case c,
  CaseStep step, {
  String comment = '',
  DateTime? at,
}) => HomeWorkItem(
  kind: HomeWorkKind.step,
  id: step.id,
  patientId: c.patientId,
  caseId: c.id,
  stepOrder: step.order,
  stepNameAr: step.nameAr,
  stepNameEn: step.nameEn,
  tooth: c.tooth,
  comment: comment,
  at: at,
);

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

int _bySessionTime(ScheduleEntry a, ScheduleEntry b) {
  final byStart = (a.startTime ?? '').compareTo(b.startTime ?? '');
  if (byStart != 0) return byStart;
  final bySession = a.sessionId.compareTo(b.sessionId);
  return bySession != 0 ? bySession : a.assignmentId.compareTo(b.assignmentId);
}

/// Oldest first; an item without a time goes last; then diagnoses before steps, by ID.
int _oldestFirst(HomeWorkItem a, HomeWorkItem b) {
  final x = a.at;
  final y = b.at;
  if (x != null && y != null) {
    final byTime = x.compareTo(y);
    if (byTime != 0) return byTime;
  } else if (x != null || y != null) {
    return x == null ? 1 : -1;
  }
  final byKind = a.kind.index.compareTo(b.kind.index);
  return byKind != 0 ? byKind : a.id.compareTo(b.id);
}
