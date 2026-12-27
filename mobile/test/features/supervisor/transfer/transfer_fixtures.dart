import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/features/supervisor/transfer/model/transfer_repository.dart';
import 'package:spu_dental/features/supervisor/transfer/viewmodel/transfer_providers.dart';
import 'package:spu_dental/shared/models/clinics.dart';
import 'package:spu_dental/shared/models/patients.dart';
import 'package:spu_dental/shared/models/scheduling.dart';

Map<String, Object?> patientJson({int id = 51, String name = 'سامر الخطيب'}) =>
    <String, Object?>{
      'id': id,
      'file_no': '2026-${id.toString().padLeft(4, '0')}',
      'full_name': name,
      'sex': 'male',
      'date_of_birth': '1990-04-01',
      'national_id': null,
      'phone': '0933000$id',
      'job': '',
      'address': 'Damascus',
      'registered_at': '2026-11-01T09:00:00Z',
    };

/// A row of GET /patients/.
Map<String, Object?> patientRowJson({
  int id = 51,
  String name = 'سامر الخطيب',
  List<Map<String, Object?>> alerts = const [],
}) => <String, Object?>{...patientJson(id: id, name: name), 'alerts': alerts};

PatientRow patientRow({int id = 51, String name = 'سامر الخطيب'}) =>
    PatientRow.fromJson(patientRowJson(id: id, name: name));

/// One active assignment of GET /patients/{id}/ (names empty unless given: the fallback).
Map<String, Object?> assignmentJson({
  int id = 1,
  int studentId = 7,
  String purpose = 'treatment',
  int? caseId = 30,
  String nameAr = '',
  String nameEn = '',
}) => <String, Object?>{
  'id': id,
  'student_id': studentId,
  'student_name_ar': nameAr,
  'student_name_en': nameEn,
  'purpose': purpose,
  'case_id': caseId,
  'started_at': '2026-12-01T09:00:00Z',
};

/// GET /patients/{id}/: by default student 7 has the patient for a diagnosis and case 30.
Map<String, Object?> recordJson({
  int id = 51,
  List<Map<String, Object?>>? assignments,
  List<Map<String, Object?>> alerts = const [],
}) => <String, Object?>{
  'alerts': alerts,
  'patient': patientJson(id: id),
  'assignments':
      assignments ??
      [
        assignmentJson(purpose: 'diagnosis', caseId: null),
        assignmentJson(id: 2),
      ],
};

PatientRecord record({
  int id = 51,
  List<Map<String, Object?>>? assignments,
  List<Map<String, Object?>> alerts = const [],
}) => PatientRecord.fromJson(
  recordJson(id: id, assignments: assignments, alerts: alerts),
);

/// One clinic of GET /clinics/.
Map<String, Object?> clinicJson({
  int id = 4,
  String number = '2',
  String name = 'عيادة اللبية',
  String type = 'treatment',
}) => <String, Object?>{
  'id': id,
  'number': number,
  'name': name,
  'type': type,
  'department_id': 1,
  'building': 'A',
  'floor': '1',
};

ClinicWithChairs clinic({
  int id = 4,
  String number = '2',
  String name = 'عيادة اللبية',
  String type = 'treatment',
}) => ClinicWithChairs.fromJson(
  clinicJson(id: id, number: number, name: name, type: type),
);

/// One `SeatableStudent` of GET /clinics/{id}/seatable-students/.
Map<String, Object?> studentJson({
  int id = 8,
  String nameAr = 'عمر نجار',
  String nameEn = 'Omar Najjar',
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
  int id = 8,
  String nameAr = 'عمر نجار',
  String nameEn = 'Omar Najjar',
}) => SeatableStudent.fromJson(
  studentJson(id: id, nameAr: nameAr, nameEn: nameEn),
);

/// The answer of POST /patients/{id}/transfer/.
Map<String, Object?> transferJson({
  int patientId = 51,
  int from = 7,
  int to = 8,
  String reason = 'الطالب في إجازة مرضية',
  List<int> moved = const [30],
}) => <String, Object?>{
  'id': 90,
  'patient_id': patientId,
  'from_student_id': from,
  'to_student_id': to,
  'reason': reason,
  'at': '2026-12-14T10:30:00Z',
  'moved_case_ids': moved,
};

/// A [TransferRepository] in memory. [error] is thrown by the call named in [failing]
/// (every call when [failing] is null). While [gate] is set, transfer waits for it.
class FakeTransferRepository implements TransferRepository {
  FakeTransferRepository({
    List<PatientRow>? patients,
    PatientRecord? patientRecord,
    List<ClinicWithChairs>? clinics,
    List<SeatableStudent>? students,
  }) : patientList =
           patients ?? [patientRow(), patientRow(id: 52, name: 'رنا سليمان')],
       recordValue = patientRecord ?? record(),
       clinicList =
           clinics ??
           [
             clinic(id: 9, number: '10', name: 'عيادة التعويضات'),
             clinic(),
             clinic(id: 3, number: '1', name: 'المخبر', type: 'lab'),
           ],
       studentList =
           students ??
           [
             student(id: 7, nameAr: 'ليلى حداد', nameEn: 'Layla Haddad'),
             student(),
           ];

  List<PatientRow> patientList;
  PatientRecord recordValue;
  List<ClinicWithChairs> clinicList;
  List<SeatableStudent> studentList;
  Object? error;
  String? failing;
  Completer<void>? gate;
  int recordLoads = 0;
  final patientSearches = <String?>[];
  final studentSearches = <(int, String?)>[];
  final transfers = <(int, TransferRequest)>[];

  Future<T> _answer<T>(String call, T Function() value) async {
    if (error case final error? when failing == null || failing == call) {
      throw error;
    }
    return value();
  }

  @override
  Future<List<PatientRow>> patients({String? search}) {
    patientSearches.add(search);
    return _answer(
      'patients',
      () => [
        for (final p in patientList)
          if (search == null || p.fullName.contains(search)) p,
      ],
    );
  }

  @override
  Future<PatientRecord> patient(int id) {
    recordLoads++;
    return _answer('patient', () => recordValue);
  }

  @override
  Future<List<ClinicWithChairs>> clinics() =>
      _answer('clinics', () => clinicList);

  @override
  Future<List<SeatableStudent>> students(int clinicId, {String? search}) {
    studentSearches.add((clinicId, search));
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
  Future<Transfer> transfer(int patientId, TransferRequest request) async {
    transfers.add((patientId, request));
    await gate?.future;
    return _answer(
      'transfer',
      () => Transfer.fromJson(
        transferJson(
          patientId: patientId,
          from: request.fromStudentId ?? 7,
          to: request.toStudentId,
          reason: request.reason,
        ),
      ),
    );
  }
}

List<Override> transferOverrides(FakeTransferRepository repository) => [
  transferRepositoryProvider.overrideWithValue(repository),
];

ProviderContainer transferContainer(FakeTransferRepository repository) =>
    ProviderContainer(overrides: transferOverrides(repository));
