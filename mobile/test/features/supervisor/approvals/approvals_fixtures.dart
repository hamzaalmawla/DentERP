import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/features/supervisor/approvals/model/approvals_repository.dart';
import 'package:spu_dental/features/supervisor/approvals/viewmodel/approvals_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/models/clinics.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/lookups.dart';
import 'package:spu_dental/shared/models/media.dart';
import 'package:spu_dental/shared/models/patients.dart';
import 'package:spu_dental/shared/models/workcards.dart';

import '../../../shared/clinical/clinical_fixtures.dart';

/// One `ApprovalItem` of GET /approvals/ as the API sends it.
/// With [named] false the patient and student were not found: their names are empty.
Map<String, Object?> approvalJson({
  int id = 1,
  String type = 'diagnosis',
  int clinicId = 4,
  bool named = true,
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
  'patient_name': named ? 'مريض $id' : '',
  'patient_file_no': named ? '2026-00005$id' : '',
  'student_name_ar': named ? 'سارة' : '',
  'student_name_en': named ? 'Sara' : '',
};

ApprovalItem approval({
  int id = 1,
  String type = 'diagnosis',
  int clinicId = 4,
  bool named = true,
}) => ApprovalItem.fromJson(
  approvalJson(id: id, type: type, clinicId: clinicId, named: named),
);

/// One `DiagnosisToRefer` of GET /diagnoses/to-refer/.
Map<String, Object?> toReferJson({
  int id = 1,
  int items = 2,
  String patientName = 'مريض 1',
}) => <String, Object?>{
  'id': id,
  'patient_id': 50 + id,
  'patient_name': patientName,
  'patient_file_no': patientName.isEmpty ? '' : '2026-00005$id',
  'clinic_id': 4,
  'approved_at': '2026-12-12T09:00:00Z',
  'items_to_refer': items,
};

DiagnosisToRefer toRefer({
  int id = 1,
  int items = 2,
  String patientName = 'مريض 1',
}) => DiagnosisToRefer.fromJson(
  toReferJson(id: id, items: items, patientName: patientName),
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

/// A submitted diagnosis with every F1 section filled, as GET /diagnoses/{id}/ sends it.
Map<String, Object?> diagnosisJson({
  int id = 1,
  String status = 'submitted',
  String returnComment = '',
  List<int> xrays = const [70],
}) => <String, Object?>{
  'id': id,
  'patient_id': 51,
  'student_id': 7,
  'clinic_id': 4,
  'status': status,
  'version': 1,
  'previous_id': null,
  'supervisor_id': 3,
  'chief_complaint': 'ألم في الرحى السفلية',
  'medical_history': [
    {'item_id': 2, 'answer': 'no', 'details': ''},
    {'item_id': 1, 'answer': 'yes', 'details': 'بنسلين'},
  ],
  'tooth_findings': [
    {'tooth': 36, 'code_id': 1},
  ],
  'soft_tissue_findings': [
    {'site_id': 1, 'is_normal': false, 'note': 'قرحة صغيرة'},
  ],
  'soft_tissue_notes': '',
  'index_scores': [
    {'definition_id': 1, 'score': 2},
  ],
  'xray_findings': 'آفة ذروية على 36',
  'xray_media_ids': xrays,
  'diagnosis_text': 'التهاب لب غير ردود',
  'plan_items': [
    {
      'id': 5,
      'treatment_type_id': 10,
      'department_id': 3,
      'teeth': [36],
      'note': 'معالجة لبية',
      'status': 'planned',
    },
  ],
  'return_comment': returnComment,
  'created_at': '2026-12-11T08:00:00Z',
  'submitted_at': '2026-12-12T07:30:00Z',
  'returned_at': null,
  'approved_at': status == 'approved' ? '2026-12-12T09:00:00Z' : null,
};

Diagnosis aDiagnosis({
  int id = 1,
  String status = 'submitted',
  String returnComment = '',
}) => Diagnosis.fromJson(
  diagnosisJson(id: id, status: status, returnComment: returnComment),
);

Map<String, Object?> patientRecordJson({
  List<Map<String, Object?>> alerts = const [],
}) => <String, Object?>{
  'alerts': alerts,
  'patient': {
    'id': 51,
    'file_no': '2026-0051',
    'full_name': 'سامر الخطيب',
    'sex': 'male',
    'date_of_birth': '1990-04-01',
    'national_id': null,
    'phone': '0999000000',
    'job': '',
    'address': '',
    'registered_at': '2026-12-01T08:00:00Z',
  },
  'assignments': <Object?>[],
};

PatientRecord aPatientRecord({bool withAlert = true}) => PatientRecord.fromJson(
  patientRecordJson(
    alerts: withAlert
        ? [
            {'item_id': 1, 'question': 'حساسية دوائية', 'details': 'بنسلين'},
          ]
        : const [],
  ),
);

Map<String, Object?> mediaJson({int id = 70}) => <String, Object?>{
  'id': id,
  'kind': 'xray',
  'patient_id': 51,
  'uploaded_by_id': 7,
  'owner': {'kind': 'diagnosis', 'object_id': 1},
  'taken_at': null,
  'has_thumbnail': true,
  'url': 'https://storage.test/xray-$id.jpg',
  'thumbnail_url': 'https://storage.test/xray-$id-thumb.jpg',
  'expires_at': '2026-12-12T08:00:00Z',
};

/// The lookups naming the fixture diagnosis's questions, sites, codes and treatments.
final reviewLookups = Lookups(
  version: 1,
  departments: const [NamedItem(id: 3, name: 'المداواة اللبية')],
  caseTypes: const [],
  treatmentTypes: const [
    TreatmentType(id: 10, name: 'معالجة لبية', departmentId: 3, caseTypeId: 1),
  ],
  toothCodes: toothCodes,
  medicalHistoryItems: const [
    MedicalHistoryItem(
      id: 1,
      question: 'حساسية دوائية',
      answerType: AnswerType.yesNoDetails,
      isAlert: true,
    ),
    MedicalHistoryItem(
      id: 2,
      question: 'سكري',
      answerType: AnswerType.yesNo,
      isAlert: true,
    ),
  ],
  softTissueSites: const [SoftTissueSite(id: 1, name: 'اللسان', area: MouthArea.tongue)],
  indexDefinitions: defaultIndexDefinitions,
  checklistItems: const [],
  faultCategories: const [],
  sessions: const [],
  settings: const LookupSettings(
    photoMaxMb: 2,
    roundMorningStart: null,
    roundMorningEnd: null,
    roundAfternoonStart: null,
    roundAfternoonEnd: null,
  ),
);

/// An [ApprovalsRepository] in memory. [error] is thrown by the call named in [failing]
/// (every call when [failing] is null). Approve and return change the stored diagnosis
/// the way the server does.
class FakeApprovalsRepository implements ApprovalsRepository {
  FakeApprovalsRepository({
    List<ApprovalItem>? items,
    List<ClinicWithChairs>? clinics,
    Diagnosis? diagnosis,
    PatientRecord? patient,
    List<DiagnosisToRefer>? toReferItems,
  }) : items = items ?? [approval(), approval(id: 2, type: 'step')],
       clinicList = clinics ?? [clinic()],
       toReferItems = toReferItems ?? [toRefer()],
       stored = diagnosis ?? _defaultDiagnosis(),
       patientRecord = patient ?? _defaultPatient();

  static Diagnosis _defaultDiagnosis() => aDiagnosis();
  static PatientRecord _defaultPatient() => aPatientRecord();

  List<ApprovalItem> items;
  List<ClinicWithChairs> clinicList;
  List<DiagnosisToRefer> toReferItems;
  Diagnosis stored;
  PatientRecord patientRecord;
  Object? error;
  String? failing;
  int queueLoads = 0;
  int toReferLoads = 0;
  final approved = <int>[];
  final returned = <(int, String)>[];

  Future<T> _answer<T>(String call, T Function() value) async {
    if (error case final error? when failing == null || failing == call) {
      throw error;
    }
    return value();
  }

  @override
  Future<List<ApprovalItem>> queue() {
    queueLoads++;
    return _answer('queue', () => items);
  }

  @override
  Future<List<DiagnosisToRefer>> diagnosesToRefer() {
    toReferLoads++;
    return _answer('toRefer', () => toReferItems);
  }

  @override
  Future<List<ClinicWithChairs>> clinics() =>
      _answer('clinics', () => clinicList);

  @override
  Future<Diagnosis> diagnosis(int id) => _answer('diagnosis', () => stored);

  @override
  Future<PatientRecord> patient(int id) =>
      _answer('patient', () => patientRecord);

  @override
  Future<MediaLinks> media(int id) =>
      _answer('media', () => MediaLinks.fromJson(mediaJson(id: id)));

  @override
  Future<Diagnosis> approve(int id) => _answer('approve', () {
    approved.add(id);
    return stored = stored.copyWith(status: DiagnosisStatus.approved);
  });

  @override
  Future<Diagnosis> returnToStudent(int id, String comment) =>
      _answer('return', () {
        returned.add((id, comment));
        return stored = stored.copyWith(
          status: DiagnosisStatus.returned,
          returnComment: comment,
        );
      });

  /// The X-rays the supervisor added: (diagnosis, media).
  final xraysAdded = <(int, int)>[];

  @override
  Future<Diagnosis> addXray(int id, int mediaId) => _answer('addXray', () {
    xraysAdded.add((id, mediaId));
    return stored = stored.copyWith(
      xrayMediaIds: {...stored.xrayMediaIds, mediaId}.toList(),
    );
  });
}

List<Override> approvalsOverrides(FakeApprovalsRepository repository) => [
  approvalsRepositoryProvider.overrideWithValue(repository),
  lookupsProvider.overrideWith((ref) async => reviewLookups),
];

ProviderContainer approvalsContainer(FakeApprovalsRepository repository) =>
    ProviderContainer(overrides: approvalsOverrides(repository));
