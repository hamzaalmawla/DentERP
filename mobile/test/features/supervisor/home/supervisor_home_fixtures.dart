import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/features/supervisor/home/model/supervisor_home_repository.dart';
import 'package:spu_dental/features/supervisor/home/viewmodel/supervisor_home_providers.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/patients.dart';
import 'package:spu_dental/shared/models/referrals.dart';
import 'package:spu_dental/shared/models/scheduling.dart';
import 'package:spu_dental/shared/models/workcards.dart';

import '../../profile/fake_profile.dart';

/// One `ApprovalItem` of GET /approvals/ as the API sends it.
Map<String, Object?> approvalJson({
  int id = 1,
  String type = 'step',
  int clinicId = 4,
}) => <String, Object?>{
  'type': type,
  'id': id,
  'patient_id': 50 + id,
  'student_id': 7,
  'clinic_id': clinicId,
  'submitted_at': '2026-12-12T07:30:00Z',
  'case_id': type == 'step' ? 9 : null,
  'step_order': type == 'step' ? 2 : null,
  'step_name_ar': type == 'step' ? 'تحضير القناة' : '',
  'step_name_en': type == 'step' ? 'Canal preparation' : '',
  'patient_name': 'مريض $id',
  'patient_file_no': '2026-00005$id',
  'student_name_ar': 'سارة',
  'student_name_en': 'Sara',
};

ApprovalItem approval({int id = 1, String type = 'step'}) =>
    ApprovalItem.fromJson(approvalJson(id: id, type: type));

/// One `ScheduleEntry` of GET /schedule/ (a supervisor gets their clinics for today).
Map<String, Object?> entryJson({
  int assignmentId = 1,
  int sessionId = 1,
  int clinicId = 4,
  String clinicNumber = '2',
  String clinicNameAr = 'عيادة اللبية',
  String clinicNameEn = 'Endodontics clinic',
  int studentId = 7,
  bool? present,
}) => <String, Object?>{
  'assignment_id': assignmentId,
  'day': '2026-12-12',
  'session_id': sessionId,
  'session_name_ar': 'الجلسة الأولى',
  'session_name_en': 'First session',
  'start_time': '08:00:00',
  'end_time': '10:00:00',
  'clinic_id': clinicId,
  'clinic_number': clinicNumber,
  'clinic_name_ar': clinicNameAr,
  'clinic_name_en': clinicNameEn,
  'chair_id': 30 + assignmentId,
  'chair_display_name': '${assignmentId + 2}',
  'course_id': 5,
  'course_code': 'ENDO-401',
  'course_name_ar': 'مداواة لبية ١',
  'course_name_en': 'Endodontics 1',
  'student_id': studentId,
  'present': present,
};

ScheduleEntry entry({
  int assignmentId = 1,
  int sessionId = 1,
  int clinicId = 4,
  String clinicNumber = '2',
  String clinicNameAr = 'عيادة اللبية',
  String clinicNameEn = 'Endodontics clinic',
  int studentId = 7,
  bool? present,
}) => ScheduleEntry.fromJson(
  entryJson(
    assignmentId: assignmentId,
    sessionId: sessionId,
    clinicId: clinicId,
    clinicNumber: clinicNumber,
    clinicNameAr: clinicNameAr,
    clinicNameEn: clinicNameEn,
    studentId: studentId,
    present: present,
  ),
);

/// One `Referral` of GET /referrals/.
Map<String, Object?> referralJson({int id = 1, String status = 'sent'}) =>
    <String, Object?>{
      'id': id,
      'patient_id': 60 + id,
      'patient_name': 'مريض $id',
      'patient_file_no': '2026-0000${60 + id}',
      'diagnosis_id': 3,
      'from_clinic_id': 1,
      'to_clinic_id': 4,
      'referred_by_id': 2,
      'plan_item_ids': [11],
      'procedure': 'Root canal treatment',
      'note': '',
      'status': status,
      'sent_at': '2026-12-11T09:00:00Z',
      'accepted_by_id': null,
      'accepted_at': null,
      'assigned_student_id': null,
      'assigned_at': null,
      'reject_reason': '',
      'rejected_at': null,
      'completed_at': null,
      'age_days': 1,
    };

Referral referral({int id = 1, String status = 'sent'}) =>
    Referral.fromJson(referralJson(id: id, status: status));

/// One `QueueEntry` of GET /diagnosis-queue/.
Map<String, Object?> queueJson({int id = 1, String status = 'waiting'}) =>
    <String, Object?>{
      'id': id,
      'patient': <String, Object?>{
        'id': 70 + id,
        'file_no': 'P-00$id',
        'full_name': 'مريض $id',
        'sex': 'female',
        'date_of_birth': null,
      },
      'clinic_id': 1,
      'status': status,
      'sent_at': '2026-12-12T07:00:00Z',
      'assigned_student_id': null,
      'assigned_at': null,
    };

QueueEntry queueEntry({int id = 1, String status = 'waiting'}) =>
    QueueEntry.fromJson(queueJson(id: id, status: status));

/// One `DiagnosisToRefer` of GET /diagnoses/to-refer/.
Map<String, Object?> toReferJson({int id = 1}) => <String, Object?>{
  'id': id,
  'patient_id': 50 + id,
  'patient_name': 'مريض $id',
  'patient_file_no': '2026-00005$id',
  'clinic_id': 1,
  'approved_at': '2026-12-12T09:00:00Z',
  'items_to_refer': 1,
};

DiagnosisToRefer toRefer({int id = 1}) =>
    DiagnosisToRefer.fromJson(toReferJson(id: id));

/// A [SupervisorHomeRepository] that answers with the given lists, or throws [error]
/// from the call named by [failing] (every call when [failing] is null).
class FakeSupervisorHomeRepository implements SupervisorHomeRepository {
  FakeSupervisorHomeRepository({
    this.approvalItems = const <ApprovalItem>[],
    this.schedule = const <ScheduleEntry>[],
    this.referrals = const <Referral>[],
    this.queue = const <QueueEntry>[],
    this.toReferItems = const <DiagnosisToRefer>[],
    this.casesToConfirm = const <CaseToComplete>[],
  });

  List<ApprovalItem> approvalItems;
  List<ScheduleEntry> schedule;
  List<Referral> referrals;
  List<QueueEntry> queue;
  List<DiagnosisToRefer> toReferItems;
  List<CaseToComplete> casesToConfirm;
  Object? error;
  String? failing;
  int loads = 0;

  Future<T> _answer<T>(String call, T value) async {
    if (call == 'approvals') loads++;
    if (error case final error? when failing == null || failing == call) {
      throw error;
    }
    return value;
  }

  @override
  Future<List<ApprovalItem>> approvals() => _answer('approvals', approvalItems);

  @override
  Future<List<ScheduleEntry>> todaySchedule() => _answer('schedule', schedule);

  @override
  Future<List<Referral>> newReferrals() => _answer('referrals', referrals);

  @override
  Future<List<QueueEntry>> diagnosisQueue() => _answer('queue', queue);

  @override
  Future<List<DiagnosisToRefer>> diagnosesToRefer() =>
      _answer('toRefer', toReferItems);

  @override
  Future<List<CaseToComplete>> casesToComplete() =>
      _answer('toComplete', casesToConfirm);
}

List<Override> supervisorHomeOverrides(
  FakeSupervisorHomeRepository repository,
) => [
  supervisorHomeRepositoryProvider.overrideWithValue(repository),
  profileOverride(role: Role.supervisor),
];

ProviderContainer supervisorHomeContainer(
  FakeSupervisorHomeRepository repository,
) => ProviderContainer(overrides: supervisorHomeOverrides(repository));
