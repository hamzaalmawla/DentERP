import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/features/supervisor/referrals/model/referrals.dart';
import 'package:spu_dental/features/supervisor/referrals/model/referrals_repository.dart';
import 'package:spu_dental/features/supervisor/referrals/viewmodel/referrals_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/models/clinics.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/lookups.dart';
import 'package:spu_dental/shared/models/referrals.dart';

/// One `Referral` of GET /referrals/ as the API sends it.
Map<String, Object?> referralJson({
  int id = 1,
  int patientId = 51,
  String patientName = 'سارة الأحمد',
  String patientFileNo = '2026-000051',
  int? diagnosisId = 1,
  int fromClinicId = 4,
  int toClinicId = 12,
  List<int> planItemIds = const [5],
  String procedure = 'معالجة لبية للرحى 36',
  String note = 'ألم ليلي',
  String status = 'sent',
  int ageDays = 2,
  int? assignedStudentId,
  String rejectReason = '',
}) => <String, Object?>{
  'id': id,
  'patient_id': patientId,
  'patient_name': patientName,
  'patient_file_no': patientFileNo,
  'diagnosis_id': diagnosisId,
  'from_clinic_id': fromClinicId,
  'to_clinic_id': toClinicId,
  'referred_by_id': 3,
  'plan_item_ids': planItemIds,
  'procedure': procedure,
  'note': note,
  'status': status,
  'sent_at': '2026-12-12T07:30:00Z',
  'accepted_by_id': status == 'sent' || status == 'rejected' ? null : 20,
  'accepted_at': status == 'sent' || status == 'rejected'
      ? null
      : '2026-12-12T09:00:00Z',
  'assigned_student_id': assignedStudentId,
  'assigned_at': assignedStudentId == null ? null : '2026-12-13T09:00:00Z',
  'reject_reason': rejectReason,
  'rejected_at': status == 'rejected' ? '2026-12-12T10:00:00Z' : null,
  'completed_at': status == 'completed' ? '2026-12-14T10:00:00Z' : null,
  'age_days': ageDays,
};

Referral referral({
  int id = 1,
  String patientName = 'سارة الأحمد',
  int? diagnosisId = 1,
  int fromClinicId = 4,
  int toClinicId = 12,
  List<int> planItemIds = const [5],
  String procedure = 'معالجة لبية للرحى 36',
  String status = 'sent',
  int ageDays = 2,
}) => Referral.fromJson(
  referralJson(
    id: id,
    patientName: patientName,
    diagnosisId: diagnosisId,
    fromClinicId: fromClinicId,
    toClinicId: toClinicId,
    planItemIds: planItemIds,
    procedure: procedure,
    status: status,
    ageDays: ageDays,
  ),
);

/// One clinic of GET /clinics/ (names come in the request language).
Map<String, Object?> clinicJson({
  int id = 12,
  String number = '5',
  String name = 'عيادة المداواة',
  String type = 'treatment',
  int? departmentId = 3,
}) => <String, Object?>{
  'id': id,
  'number': number,
  'name': name,
  'type': type,
  'department_id': departmentId,
  'building': 'A',
  'floor': '2',
};

ClinicWithChairs clinic({
  int id = 12,
  String number = '5',
  String name = 'عيادة المداواة',
  String type = 'treatment',
  int? departmentId = 3,
}) => ClinicWithChairs.fromJson(
  clinicJson(
    id: id,
    number: number,
    name: name,
    type: type,
    departmentId: departmentId,
  ),
);

/// The clinics of the fixtures: the diagnosis clinic (4), two endodontics clinics (12,
/// 13), a prosthodontics clinic (14) and an endodontics lab (15, not a treatment clinic).
List<ClinicWithChairs> fixtureClinics() => [
  clinic(
    id: 4,
    number: '2',
    name: 'عيادة التشخيص',
    type: 'diagnosis',
    departmentId: null,
  ),
  clinic(id: 13, number: '10', name: 'عيادة المداواة ٢'),
  clinic(),
  clinic(id: 14, number: '7', name: 'عيادة التعويضات', departmentId: 4),
  clinic(id: 15, number: '9', name: 'مخبر المداواة', type: 'lab'),
];

Map<String, Object?> planItemJson({
  required int id,
  int treatmentTypeId = 10,
  int departmentId = 3,
  List<int> teeth = const [36],
  String status = 'planned',
}) => <String, Object?>{
  'id': id,
  'treatment_type_id': treatmentTypeId,
  'department_id': departmentId,
  'teeth': teeth,
  'note': '',
  'status': status,
};

/// An approved diagnosis with five plan items: 5 and 9 planned (endodontics), 6 already
/// referred, 7 planned in prosthodontics, 8 done. Item 9 is also in an open referral of
/// the sent list, so it cannot be chosen either.
Map<String, Object?> diagnosisJson({int id = 1, String status = 'approved'}) =>
    <String, Object?>{
      'id': id,
      'patient_id': 51,
      'student_id': 7,
      'clinic_id': 4,
      'status': status,
      'version': 1,
      'previous_id': null,
      'supervisor_id': 3,
      'chief_complaint': 'ألم في الرحى السفلية',
      'medical_history': <Object?>[],
      'tooth_findings': <Object?>[],
      'soft_tissue_findings': <Object?>[],
      'soft_tissue_notes': '',
      'index_scores': <Object?>[],
      'xray_findings': '',
      'xray_media_ids': <Object?>[],
      'diagnosis_text': 'التهاب لب غير ردود',
      'plan_items': [
        planItemJson(id: 5),
        planItemJson(id: 6, treatmentTypeId: 11, status: 'referred'),
        planItemJson(id: 7, treatmentTypeId: 12, departmentId: 4),
        planItemJson(id: 8, status: 'done'),
        planItemJson(id: 9, teeth: [46]),
      ],
      'return_comment': '',
      'created_at': '2026-12-11T08:00:00Z',
      'submitted_at': '2026-12-12T07:30:00Z',
      'returned_at': null,
      'approved_at': status == 'approved' ? '2026-12-12T09:00:00Z' : null,
    };

Diagnosis aDiagnosis({String status = 'approved'}) =>
    Diagnosis.fromJson(diagnosisJson(status: status));

/// One `Candidate` of GET /referrals/{id}/eligible-students/.
Map<String, Object?> candidateJson({
  int studentId = 7,
  String nameAr = 'ليلى حداد',
  String nameEn = 'Layla Haddad',
  int completed = 1,
  int required = 4,
}) => <String, Object?>{
  'student_id': studentId,
  'enrollment_id': 100 + studentId,
  'course_id': 30,
  'name_ar': nameAr,
  'name_en': nameEn,
  'university_id': '20210$studentId',
  'completed_count': completed,
  'required_count': required,
};

Candidate candidate({
  int studentId = 7,
  String nameAr = 'ليلى حداد',
  String nameEn = 'Layla Haddad',
  int completed = 1,
  int required = 4,
}) => Candidate.fromJson(
  candidateJson(
    studentId: studentId,
    nameAr: nameAr,
    nameEn: nameEn,
    completed: completed,
    required: required,
  ),
);

/// The lookups naming the fixture plan's treatments and departments.
const referralsLookups = Lookups(
  version: 1,
  departments: [
    NamedItem(id: 3, name: 'المداواة اللبية'),
    NamedItem(id: 4, name: 'التعويضات'),
  ],
  caseTypes: [],
  treatmentTypes: [
    TreatmentType(id: 10, name: 'معالجة لبية', departmentId: 3, caseTypeId: 1),
    TreatmentType(id: 11, name: 'إعادة معالجة', departmentId: 3, caseTypeId: 1),
    TreatmentType(id: 12, name: 'تاج', departmentId: 4, caseTypeId: 2),
  ],
  toothCodes: [],
  medicalHistoryItems: [],
  softTissueSites: [],
  indexDefinitions: [],
  checklistItems: [],
  faultCategories: [],
  sessions: [],
  settings: LookupSettings(
    photoMaxMb: 2,
    roundMorningStart: null,
    roundMorningEnd: null,
    roundAfternoonStart: null,
    roundAfternoonEnd: null,
  ),
);

/// A [ReferralsRepository] in memory. [error] is thrown by the call named in [failing]
/// (every call when [failing] is null). Accept, reject and assign change the stored
/// referral the way the server does. While [gate] is set, the actions wait for it.
class FakeReferralsRepository implements ReferralsRepository {
  FakeReferralsRepository({
    List<Referral>? incoming,
    List<Referral>? outgoing,
    List<ClinicWithChairs>? clinics,
    Diagnosis? diagnosis,
    List<Candidate>? candidates,
  }) : incoming =
           incoming ??
           [
             referral(),
             referral(
               id: 2,
               status: 'accepted',
               procedure: 'إعادة معالجة',
               ageDays: 5,
             ),
           ],
       outgoing =
           outgoing ??
           [
             referral(
               id: 3,
               toClinicId: 13,
               planItemIds: [9],
               status: 'accepted',
               ageDays: 0,
             ),
             referral(
               id: 4,
               toClinicId: 13,
               planItemIds: [5],
               status: 'rejected',
             ),
           ],
       clinicList = clinics ?? fixtureClinics(),
       stored = diagnosis ?? aDiagnosis(),
       candidateList =
           candidates ??
           [
             candidate(),
             candidate(
               studentId: 8,
               nameAr: 'عمر نجار',
               nameEn: 'Omar Najjar',
               completed: 3,
             ),
           ];

  List<Referral> incoming;
  List<Referral> outgoing;
  List<ClinicWithChairs> clinicList;
  Diagnosis stored;
  List<Candidate> candidateList;
  Object? error;
  String? failing;
  Completer<void>? gate;
  final lists = <(ReferralDirection?, ReferralStatus?)>[];
  final clinicTypes = <ClinicType?>[];
  final created = <Map<String, Object?>>[];
  final accepted = <int>[];
  final rejected = <(int, String)>[];
  final candidateLoads = <int>[];
  final assigned = <(int, int)>[];

  Future<T> _answer<T>(String call, T Function() value) async {
    if (error case final error? when failing == null || failing == call) {
      throw error;
    }
    return value();
  }

  @override
  Future<List<Referral>> referrals({
    ReferralDirection? direction,
    ReferralStatus? status,
  }) {
    lists.add((direction, status));
    return _answer('list', () {
      final all = switch (direction) {
        ReferralDirection.incoming => incoming,
        ReferralDirection.outgoing => outgoing,
        null => [...incoming, ...outgoing],
      };
      return [
        for (final r in all)
          if (status == null || r.status == status) r,
      ];
    });
  }

  @override
  Future<List<ClinicWithChairs>> clinics({ClinicType? type}) {
    clinicTypes.add(type);
    return _answer(
      'clinics',
      () => [
        for (final c in clinicList)
          if (type == null || c.type == type) c,
      ],
    );
  }

  @override
  Future<Diagnosis> diagnosis(int id) => _answer('diagnosis', () => stored);

  @override
  Future<Referral> create(ReferralCreateRequest request) =>
      _answer('create', () {
        created.add(request.toJson());
        return referral(
          id: 40,
          toClinicId: request.toClinicId,
          planItemIds: request.planItemIds,
          procedure: request.procedure,
          ageDays: 0,
        );
      });

  @override
  Future<Referral> accept(int id) async {
    accepted.add(id);
    await gate?.future;
    return _answer('accept', () => _move(id, ReferralStatus.accepted));
  }

  @override
  Future<Referral> reject(int id, String reason) async {
    rejected.add((id, reason));
    await gate?.future;
    return _answer('reject', () => _move(id, ReferralStatus.rejected));
  }

  @override
  Future<List<Candidate>> eligibleStudents(int id) {
    candidateLoads.add(id);
    return _answer('candidates', () => candidateList);
  }

  @override
  Future<ReferralAssigned> assign(int id, int studentId) async {
    assigned.add((id, studentId));
    await gate?.future;
    return _answer('assign', () {
      final moved = _move(id, ReferralStatus.assigned);
      return ReferralAssigned.fromJson({
        ...referralJson(
          id: id,
          status: 'assigned',
          assignedStudentId: studentId,
          planItemIds: moved.planItemIds,
        ),
        'case_id': 90,
      });
    });
  }

  Referral _move(int id, ReferralStatus status) {
    final moved = incoming
        .firstWhere((r) => r.id == id, orElse: () => throw notFound)
        .copyWith(status: status);
    incoming = [for (final r in incoming) r.id == id ? moved : r];
    return moved;
  }
}

const notFound = ApiError(code: 'not_found', statusCode: 404);

List<Override> referralsOverrides(FakeReferralsRepository repository) => [
  referralsRepositoryProvider.overrideWithValue(repository),
  lookupsProvider.overrideWith((ref) async => referralsLookups),
];

ProviderContainer referralsContainer(FakeReferralsRepository repository) =>
    ProviderContainer(overrides: referralsOverrides(repository));
