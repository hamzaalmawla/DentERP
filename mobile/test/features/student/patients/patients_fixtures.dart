import 'package:spu_dental/features/student/patients/model/patient_file.dart';
import 'package:spu_dental/features/student/patients/model/patients_repository.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/lookups.dart';
import 'package:spu_dental/shared/models/media.dart';
import 'package:spu_dental/shared/models/pagination.dart';
import 'package:spu_dental/shared/models/patients.dart';
import 'package:spu_dental/shared/models/referrals.dart';

import '../../../shared/lookups/lookups_fixtures.dart';

/// An alert answer as the server sends it.
Map<String, Object?> alertJson(String question, [String details = '']) => <String, Object?>{
  'item_id': question.length,
  'question': question,
  'details': details,
};

Map<String, Object?> patientJson(int id, String name) => <String, Object?>{
  'id': id,
  'file_no': 'F-$id',
  'full_name': name,
  'sex': 'female',
  'date_of_birth': '1990-04-02',
  'national_id': '0102030405$id',
  'phone': '0933000$id',
  'job': 'Teacher',
  'address': 'Damascus',
  'registered_at': '2026-11-01T09:00:00Z',
};

/// A row of GET /patients/.
Map<String, Object?> rowJson(int id, String name, {List<Map<String, Object?>> alerts = const []}) =>
    <String, Object?>{...patientJson(id, name), 'alerts': alerts};

/// A GET /patients/ page.
Map<String, Object?> pageJson(List<Map<String, Object?>> rows, {String? next}) => <String, Object?>{
  'count': rows.length,
  'next': next,
  'previous': null,
  'results': rows,
};

/// A GET /patients/{id}/ body.
Map<String, Object?> recordJson(
  int id,
  String name, {
  List<Map<String, Object?>> alerts = const [],
}) => <String, Object?>{
  'alerts': alerts,
  'patient': patientJson(id, name),
  'assignments': [
    {
      'id': 3,
      'student_id': 7,
      'student_name_ar': 'ليلى حداد',
      'student_name_en': 'Layla Haddad',
      'purpose': 'diagnosis',
      'case_id': null,
      'started_at': '2026-12-01T09:00:00Z',
    },
  ],
};

PatientRow row(int id, String name, {List<Map<String, Object?>> alerts = const []}) =>
    PatientRow.fromJson(rowJson(id, name, alerts: alerts));

Paginated<PatientRow> page(List<PatientRow> rows, {String? next}) =>
    Paginated<PatientRow>(count: rows.length, next: next, previous: null, results: rows);

PatientRecord record(int id, String name, {List<Map<String, Object?>> alerts = const []}) =>
    PatientRecord.fromJson(recordJson(id, name, alerts: alerts));

/// The file of a patient, with empty lists unless given.
PatientFile patientFile(
  PatientRecord record, {
  List<Diagnosis> diagnoses = const [],
  List<Referral> referrals = const [],
  List<Media> media = const [],
}) => PatientFile(record: record, diagnoses: diagnoses, referrals: referrals, media: media);

PlanItem planItem(int id, PlanItemStatus status, {int treatmentTypeId = 5}) => PlanItem(
  id: id,
  treatmentTypeId: treatmentTypeId,
  departmentId: 1,
  teeth: const [11, 21],
  note: '',
  status: status,
);

Diagnosis diagnosis(
  int id, {
  DiagnosisStatus status = DiagnosisStatus.approved,
  List<PlanItem>? plan,
}) => Diagnosis(
  id: id,
  patientId: 1,
  studentId: 7,
  clinicId: 2,
  status: status,
  version: 1,
  previousId: null,
  supervisorId: 9,
  chiefComplaint: 'Pain',
  medicalHistory: const [],
  toothFindings: const [],
  softTissueFindings: const [],
  softTissueNotes: '',
  indexScores: const [],
  xrayFindings: '',
  xrayMediaIds: const [],
  diagnosisText: 'Pulpitis',
  planItems: plan ?? [planItem(1, PlanItemStatus.planned)],
  returnComment: '',
  createdAt: DateTime.utc(2026, 12, 1),
  submittedAt: null,
  returnedAt: null,
  approvedAt: null,
);

Referral referral(int id, ReferralStatus status) => Referral(
  id: id,
  patientId: 1,
  patientName: 'Sara',
  patientFileNo: '2026-000001',
  diagnosisId: 1,
  fromClinicId: 2,
  toClinicId: 3,
  referredById: 9,
  planItemIds: const [1],
  procedure: 'Root canal',
  note: '',
  status: status,
  sentAt: DateTime.utc(2026, 12, 2),
  acceptedById: null,
  acceptedAt: null,
  assignedStudentId: null,
  assignedAt: null,
  rejectReason: '',
  rejectedAt: null,
  completedAt: null,
  ageDays: 1,
);

Media media(int id, MediaKind kind) => Media(
  id: id,
  kind: kind,
  patientId: 1,
  uploadedById: 7,
  owner: null,
  takenAt: DateTime.utc(2026, 12, 3),
  hasThumbnail: true,
);

/// The signed links of [media]; every [serial] is a new link.
MediaLinks linksOf(Media media, {int serial = 1}) => MediaLinks(
  id: media.id,
  kind: media.kind,
  patientId: media.patientId,
  uploadedById: media.uploadedById,
  owner: media.owner,
  takenAt: media.takenAt,
  hasThumbnail: media.hasThumbnail,
  url: 'https://files.test/media/${media.id}?signature=$serial',
  thumbnailUrl: 'https://files.test/media/${media.id}/thumb?signature=$serial',
  expiresAt: DateTime.utc(2026, 12, 3, 0, 10),
);

/// Lookups with treatment type 5 named [treatment].
Lookups lookupsWith({String treatment = 'Endodontic treatment'}) {
  final body = lookupsBody(1);
  body['treatment_types'] = [
    {'id': 5, 'name': treatment, 'department_id': 1, 'case_type_id': 1},
  ];
  return Lookups.fromJson(body);
}

/// An in-memory [PatientsRepository]: the pages by number, the files by id, and every call.
class FakePatientsRepository implements PatientsRepository {
  FakePatientsRepository({Map<int, Paginated<PatientRow>>? pages, Map<int, PatientFile>? files})
    : pages = pages ?? <int, Paginated<PatientRow>>{},
      files = files ?? <int, PatientFile>{};

  final Map<int, Paginated<PatientRow>> pages;
  final Map<int, PatientFile> files;
  Object? failWith;
  final List<(int, String?)> listCalls = <(int, String?)>[];
  final List<int> fileCalls = <int>[];

  /// The media whose links were asked for, in order.
  final List<int> linkCalls = <int>[];
  Object? linksFailWith;

  @override
  Future<Paginated<PatientRow>> myPatients({int page = 1, String? search}) async {
    listCalls.add((page, search));
    if (failWith case final error?) throw error;
    final result =
        pages[page] ??
        const Paginated<PatientRow>(count: 0, next: null, previous: null, results: []);
    if (search == null || search.isEmpty) return result;
    return result.copyWith(
      results: result.results.where((r) => r.fullName.contains(search)).toList(),
    );
  }

  @override
  Future<PatientFile> patientFile(int id) async {
    fileCalls.add(id);
    if (failWith case final error?) throw error;
    return files[id]!;
  }

  @override
  Future<MediaLinks> mediaLinks(int mediaId) async {
    linkCalls.add(mediaId);
    if (linksFailWith case final error?) throw error;
    final item = files.values.expand((file) => file.media).firstWhere((m) => m.id == mediaId);
    return linksOf(item, serial: linkCalls.length);
  }
}
