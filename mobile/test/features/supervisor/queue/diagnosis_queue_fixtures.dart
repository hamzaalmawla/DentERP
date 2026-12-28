import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/features/supervisor/queue/model/diagnosis_queue_repository.dart';
import 'package:spu_dental/features/supervisor/queue/viewmodel/diagnosis_queue_providers.dart';
import 'package:spu_dental/shared/models/clinics.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/patients.dart';
import 'package:spu_dental/shared/models/scheduling.dart';

/// One `QueueEntry` of GET /diagnosis-queue/ as the API sends it.
Map<String, Object?> queueEntryJson({
  int id = 1,
  int clinicId = 4,
  String status = 'waiting',
  String name = 'سامر الخطيب',
  int? studentId,
}) => <String, Object?>{
  'id': id,
  'patient': {
    'id': 50 + id,
    'file_no': '2026-${(50 + id).toString().padLeft(4, '0')}',
    'full_name': name,
    'sex': 'male',
    'date_of_birth': '1990-04-01',
  },
  'clinic_id': clinicId,
  'status': status,
  'sent_at': '2026-12-12T07:30:00Z',
  'assigned_student_id': studentId,
  'assigned_at': studentId == null ? null : '2026-12-12T09:00:00Z',
};

QueueEntry queueEntry({
  int id = 1,
  int clinicId = 4,
  String status = 'waiting',
  String name = 'سامر الخطيب',
}) => QueueEntry.fromJson(
  queueEntryJson(id: id, clinicId: clinicId, status: status, name: name),
);

/// One clinic of GET /clinics/ (names come in the request language).
Map<String, Object?> clinicJson({
  int id = 4,
  String number = '2',
  String name = 'عيادة التشخيص',
}) => <String, Object?>{
  'id': id,
  'number': number,
  'name': name,
  'type': 'diagnosis',
  'department_id': 1,
  'building': 'A',
  'floor': '1',
};

ClinicWithChairs clinic({
  int id = 4,
  String number = '2',
  String name = 'عيادة التشخيص',
}) => ClinicWithChairs.fromJson(clinicJson(id: id, number: number, name: name));

/// One `SeatableStudent` of GET /clinics/{id}/seatable-students/.
Map<String, Object?> studentJson({
  int id = 7,
  String nameAr = 'ليلى حداد',
  String nameEn = 'Layla Haddad',
  bool inClinicCourse = true,
}) => <String, Object?>{
  'id': id,
  'name_ar': nameAr,
  'name_en': nameEn,
  'university_id': '20210$id',
  'in_clinic_course': inClinicCourse,
  'students_per_chair': inClinicCourse ? 2 : null,
  'chair_id': null,
  'planned_chair_id': null,
};

SeatableStudent student({
  int id = 7,
  String nameAr = 'ليلى حداد',
  String nameEn = 'Layla Haddad',
}) => SeatableStudent.fromJson(
  studentJson(id: id, nameAr: nameAr, nameEn: nameEn),
);

/// A [DiagnosisQueueRepository] in memory. [error] is thrown by the call named in
/// [failing] (every call when [failing] is null). An assignment takes the entry out of
/// the queue, as the server does. While [gate] is set, assign waits for it.
class FakeDiagnosisQueueRepository implements DiagnosisQueueRepository {
  FakeDiagnosisQueueRepository({
    List<QueueEntry>? entries,
    List<ClinicWithChairs>? clinics,
    List<SeatableStudent>? students,
  }) : entries =
           entries ?? [queueEntry(), queueEntry(id: 2, name: 'رنا سليمان')],
       clinicList = clinics ?? [clinic()],
       studentList =
           students ??
           [
             student(),
             student(id: 8, nameAr: 'عمر نجار', nameEn: 'Omar Najjar'),
           ];

  List<QueueEntry> entries;
  List<ClinicWithChairs> clinicList;
  List<SeatableStudent> studentList;
  Object? error;
  String? failing;
  Completer<void>? gate;
  int queueLoads = 0;
  final searches = <(int, String?)>[];
  final assigned = <(int, int)>[];
  final cancelled = <(int, String)>[];

  Future<T> _answer<T>(String call, T Function() value) async {
    if (error case final error? when failing == null || failing == call) {
      throw error;
    }
    return value();
  }

  @override
  Future<List<QueueEntry>> queue() {
    queueLoads++;
    return _answer('queue', () => entries);
  }

  @override
  Future<List<ClinicWithChairs>> clinics() =>
      _answer('clinics', () => clinicList);

  @override
  Future<List<SeatableStudent>> eligibleStudents(
    int clinicId, {
    String? search,
  }) {
    searches.add((clinicId, search));
    return _answer(
      'students',
      () => [
        for (final s in studentList)
          if (search == null ||
              s.nameAr.contains(search) ||
              s.nameEn.toLowerCase().contains(search.toLowerCase()))
            s,
      ],
    );
  }

  @override
  Future<QueueEntry> assign(int entryId, int studentId) async {
    assigned.add((entryId, studentId));
    await gate?.future;
    return _answer('assign', () {
      final entry = entries.firstWhere((e) => e.id == entryId);
      entries = [
        for (final e in entries)
          if (e.id != entryId) e,
      ];
      return entry.copyWith(
        status: QueueEntryStatus.assigned,
        assignedStudentId: studentId,
        assignedAt: DateTime.utc(2026, 12, 12, 9),
      );
    });
  }

  @override
  Future<QueueEntry> cancel(int entryId, String reason) async {
    cancelled.add((entryId, reason));
    await gate?.future;
    return _answer('cancel', () {
      final entry = entries.firstWhere((e) => e.id == entryId);
      entries = [
        for (final e in entries)
          if (e.id != entryId) e,
      ];
      return entry.copyWith(status: QueueEntryStatus.cancelled);
    });
  }
}

List<Override> diagnosisQueueOverrides(
  FakeDiagnosisQueueRepository repository,
) => [diagnosisQueueRepositoryProvider.overrideWithValue(repository)];

ProviderContainer diagnosisQueueContainer(
  FakeDiagnosisQueueRepository repository,
) => ProviderContainer(overrides: diagnosisQueueOverrides(repository));
