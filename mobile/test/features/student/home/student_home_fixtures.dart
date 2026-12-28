import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/student/home/model/student_home_repository.dart';
import 'package:spu_dental/features/student/home/viewmodel/student_home_providers.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';
import 'package:spu_dental/shared/models/notifications.dart';
import 'package:spu_dental/shared/models/patients.dart';
import 'package:spu_dental/shared/models/scheduling.dart';
import 'package:spu_dental/shared/models/workcards.dart';

import '../../profile/fake_profile.dart';

/// "Today" in every test: Monday 14 December 2026, 07:45.
final today = DateTime(2026, 12, 14, 7, 45);

/// One `ScheduleEntry` of GET /schedule/ (a student gets their own chairs for 14 days).
Map<String, Object?> entryJson({
  int assignmentId = 1,
  String day = '2026-12-14',
  int sessionId = 1,
  String sessionNameAr = 'الجلسة الأولى',
  String sessionNameEn = 'First session',
  String? startTime = '08:00:00',
  String? endTime = '10:00:00',
  String chair = '3',
}) => <String, Object?>{
  'assignment_id': assignmentId,
  'day': day,
  'session_id': sessionId,
  'session_name_ar': sessionNameAr,
  'session_name_en': sessionNameEn,
  'start_time': startTime,
  'end_time': endTime,
  'clinic_id': 4,
  'clinic_number': '2',
  'clinic_name_ar': 'عيادة التشخيص',
  'clinic_name_en': 'Diagnosis clinic',
  'chair_id': 30 + assignmentId,
  'chair_display_name': chair,
  'course_id': 5,
  'course_code': 'DIAG-301',
  'course_name_ar': 'تشخيص فموي',
  'course_name_en': 'Oral diagnosis',
  'student_id': 7,
  'present': null,
};

ScheduleEntry entry({
  int assignmentId = 1,
  String day = '2026-12-14',
  int sessionId = 1,
  String sessionNameAr = 'الجلسة الأولى',
  String sessionNameEn = 'First session',
  String? startTime = '08:00:00',
  String? endTime = '10:00:00',
  String chair = '3',
}) => ScheduleEntry.fromJson(
  entryJson(
    assignmentId: assignmentId,
    day: day,
    sessionId: sessionId,
    sessionNameAr: sessionNameAr,
    sessionNameEn: sessionNameEn,
    startTime: startTime,
    endTime: endTime,
    chair: chair,
  ),
);

/// One step of a case, as GET /workcards/{id}/ sends it.
Map<String, Object?> stepJson({
  required int id,
  int caseId = 21,
  int order = 1,
  String status = 'pending',
  String nameAr = 'فتح الحجرة',
  String nameEn = 'Access opening',
  String comment = '',
  String? submittedAt,
  String? returnedAt,
}) => <String, Object?>{
  'id': id,
  'case_id': caseId,
  'order': order,
  'name_ar': nameAr,
  'name_en': nameEn,
  'status': status,
  'photo_required': false,
  'xray_required': false,
  'grading_scheme_id': 1,
  'student_id': 7,
  'note': '',
  'submitted_at': submittedAt,
  'supervisor_id': null,
  'supervisor_name_ar': '',
  'supervisor_name_en': '',
  'grade_value': null,
  'grade_code': '',
  'comment': comment,
  'approved_at': null,
  'returned_at': returnedAt,
  'media_ids': <int>[],
};

/// One case with its steps.
Map<String, Object?> caseJson({
  required int id,
  required List<Map<String, Object?>> steps,
  String status = 'open',
  int patientId = 30,
  int? tooth = 11,
}) => <String, Object?>{
  'case': <String, Object?>{
    'id': id,
    'work_card_id': 11,
    'student_id': 7,
    'course_id': 5,
    'patient_id': patientId,
    'case_type_id': 1,
    'clinic_id': 2,
    'tooth': tooth,
    'referral_id': null,
    'exercise_no': 1,
    'status': status,
    'completed_by_id': null,
    'completed_at': null,
    'created_at': '2026-11-20T09:00:00Z',
  },
  'steps': steps,
  'ready_to_complete': false,
};

Map<String, Object?> cardJson({int id = 11}) => <String, Object?>{
  'id': id,
  'enrollment_id': 3,
  'student_id': 7,
  'course_id': 5,
  'term_id': 2,
  'card_no': 'E-40$id',
  'course_name_ar': 'مداواة لبية سريرية',
  'course_name_en': 'Clinical Endodontics',
  'term_name': '2026-2027 Fall',
};

Map<String, Object?> progressJson() => <String, Object?>{
  'items': <Object?>[],
  'completed': 0,
  'required': 0,
};

/// A row of GET /workcards/.
Map<String, Object?> listItemJson({int id = 11}) => <String, Object?>{
  'card': cardJson(id: id),
  'progress': progressJson(),
};

/// GET /workcards/{id}/: the card with [cases].
Map<String, Object?> detailJson({
  int id = 11,
  List<Map<String, Object?>> cases = const [],
}) => <String, Object?>{
  'card': cardJson(id: id),
  'progress': progressJson(),
  'cases': cases,
};

WorkCardDetail card({
  int id = 11,
  List<Map<String, Object?>> cases = const [],
}) => WorkCardDetail.fromJson(detailJson(id: id, cases: cases));

/// GET /diagnoses/{id}/.
Map<String, Object?> diagnosisJson({
  int id = 1,
  String status = 'returned',
  int patientId = 51,
  String returnComment = 'أكمل السوابق المرضية',
  String? submittedAt = '2026-12-10T07:30:00Z',
  String? returnedAt = '2026-12-11T09:00:00Z',
}) => <String, Object?>{
  'id': id,
  'patient_id': patientId,
  'student_id': 7,
  'clinic_id': 4,
  'status': status,
  'version': 1,
  'previous_id': null,
  'supervisor_id': 3,
  'chief_complaint': 'ألم',
  'medical_history': <Object?>[],
  'tooth_findings': <Object?>[],
  'soft_tissue_findings': <Object?>[],
  'soft_tissue_notes': '',
  'index_scores': <Object?>[],
  'xray_findings': '',
  'xray_media_ids': <int>[],
  'diagnosis_text': '',
  'plan_items': <Object?>[],
  'return_comment': returnComment,
  'created_at': '2026-12-09T08:00:00Z',
  'submitted_at': submittedAt,
  'returned_at': returnedAt,
  'approved_at': null,
};

Diagnosis diagnosis({
  int id = 1,
  String status = 'returned',
  int patientId = 51,
  String returnComment = 'أكمل السوابق المرضية',
  String? submittedAt = '2026-12-10T07:30:00Z',
  String? returnedAt = '2026-12-11T09:00:00Z',
}) => Diagnosis.fromJson(
  diagnosisJson(
    id: id,
    status: status,
    patientId: patientId,
    returnComment: returnComment,
    submittedAt: submittedAt,
    returnedAt: returnedAt,
  ),
);

/// GET /patients/{id}/.
Map<String, Object?> patientRecordJson({
  int id = 51,
  String name = 'سامر الخطيب',
  String fileNo = '2026-0051',
}) => <String, Object?>{
  'alerts': <Object?>[],
  'patient': <String, Object?>{
    'id': id,
    'file_no': fileNo,
    'full_name': name,
    'sex': 'male',
    'date_of_birth': null,
    'national_id': null,
    'phone': '0999000000',
    'job': '',
    'address': '',
    'registered_at': '2026-12-01T08:00:00Z',
  },
  'assignments': <Object?>[],
};

Patient patient({
  int id = 51,
  String name = 'سامر الخطيب',
  String fileNo = '2026-0051',
}) => PatientRecord.fromJson(
  patientRecordJson(id: id, name: name, fileNo: fileNo),
).patient;

/// One notification of GET /notifications/.
Map<String, Object?> notificationJson({
  int id = 1,
  String type = 'step_approved',
  String title = 'تمت الموافقة على الخطوة',
  String body = 'وافق مشرفك على الخطوة.',
  String? targetKind = 'case',
  int targetId = 21,
  String? readAt,
}) => <String, Object?>{
  'id': id,
  'type': type,
  'title': title,
  'body': body,
  'target': targetKind == null
      ? null
      : <String, Object?>{'kind': targetKind, 'object_id': targetId},
  'created_at': '2026-12-13T10:00:00Z',
  'read_at': readAt,
};

AppNotification notification({
  int id = 1,
  String type = 'step_approved',
  String title = 'تمت الموافقة على الخطوة',
  String body = 'وافق مشرفك على الخطوة.',
  String? targetKind = 'case',
  int targetId = 21,
  String? readAt,
}) => AppNotification.fromJson(
  notificationJson(
    id: id,
    type: type,
    title: title,
    body: body,
    targetKind: targetKind,
    targetId: targetId,
    readAt: readAt,
  ),
);

/// A "diagnosis returned" notification about diagnosis [diagnosisId].
AppNotification diagnosisReturned({int id = 9, int diagnosisId = 1}) =>
    notification(
      id: id,
      type: 'diagnosis_returned',
      title: 'أُعيد التشخيص',
      body: 'أعاد مشرفك تشخيصك.',
      targetKind: 'diagnosis',
      targetId: diagnosisId,
    );

/// GET /notifications/ page 1.
NotificationPage notificationPage(
  List<AppNotification> results, {
  int? unreadCount,
}) => NotificationPage(
  count: results.length,
  next: null,
  previous: null,
  unreadCount: unreadCount ?? results.where((n) => n.readAt == null).length,
  results: results,
);

/// A [StudentHomeRepository] that answers with the given data, or throws [error] from the
/// call named by [failing] (every call when [failing] is null). A diagnosis or patient it
/// does not know is `not_found`.
class FakeStudentHomeRepository implements StudentHomeRepository {
  FakeStudentHomeRepository({
    this.schedule = const <ScheduleEntry>[],
    this.cards = const <WorkCardDetail>[],
    List<AppNotification> notifications = const <AppNotification>[],
    this.diagnoses = const <int, Diagnosis>{},
    this.patients = const <int, Patient>{},
  }) : page = notificationPage(notifications);

  List<ScheduleEntry> schedule;
  List<WorkCardDetail> cards;
  NotificationPage page;
  Map<int, Diagnosis> diagnoses;
  Map<int, Patient> patients;
  Object? error;
  String? failing;

  /// Holds every answer until completed.
  Completer<void>? gate;
  int loads = 0;
  final List<String> calls = [];

  Future<T> _answer<T>(String call, T Function() value) async {
    calls.add(call);
    if (call == 'schedule') loads++;
    if (gate case final gate?) await gate.future;
    if (error case final error?
        when failing == null || call.startsWith(failing!)) {
      throw error;
    }
    return value();
  }

  static Never _notFound() =>
      throw const ApiError(code: 'not_found', message: 'Not found.');

  @override
  Future<List<ScheduleEntry>> todaySchedule() =>
      _answer('schedule', () => schedule);

  @override
  Future<List<WorkCardDetail>> workCards() => _answer('workcards', () => cards);

  @override
  Future<NotificationPage> latestNotifications() =>
      _answer('notifications', () => page);

  @override
  Future<Diagnosis> diagnosis(int id) =>
      _answer('diagnosis:$id', () => diagnoses[id] ?? _notFound());

  @override
  Future<Patient> patient(int id) =>
      _answer('patient:$id', () => patients[id] ?? _notFound());
}

List<Override> studentHomeOverrides(FakeStudentHomeRepository repository) => [
  studentHomeRepositoryProvider.overrideWithValue(repository),
  studentHomeClockProvider.overrideWithValue(() => today),
  profileOverride(),
];

ProviderContainer studentHomeContainer(FakeStudentHomeRepository repository) =>
    ProviderContainer(overrides: studentHomeOverrides(repository));
