import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/features/supervisor/step_review/model/step_review_repository.dart';
import 'package:spu_dental/features/supervisor/step_review/viewmodel/step_review_providers.dart';
import 'package:spu_dental/shared/grading/grading.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_repository.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/lookups.dart';
import 'package:spu_dental/shared/models/media.dart';
import 'package:spu_dental/shared/models/patients.dart';
import 'package:spu_dental/shared/models/workcards.dart';

/// The grading schemes of the fixture lookups: 0–10, A–D and pass / fail.
const numericScheme = GradingScheme(
  id: 1,
  type: GradingType.numeric,
  min: 0,
  max: 10,
);
const codeScheme = GradingScheme(
  id: 2,
  type: GradingType.code,
  codes: ['A', 'B', 'C', 'D'],
);
const passFailScheme = GradingScheme(id: 3, type: GradingType.passFail);

/// One `Step` of a case as the API sends it.
Map<String, Object?> stepJson({
  int id = 21,
  int order = 2,
  String status = 'submitted',
  int? schemeId = 1,
  String note = 'تم تحضير القناة حتى الطول العامل',
  List<int> media = const [80, 81],
  String comment = '',
  String? gradeValue,
  String gradeCode = '',
}) => <String, Object?>{
  'id': id,
  'case_id': 9,
  'order': order,
  'name_ar': 'تحضير القناة',
  'name_en': 'Canal preparation',
  'status': status,
  'photo_required': true,
  'xray_required': false,
  'grading_scheme_id': schemeId,
  'student_id': 7,
  'note': note,
  'submitted_at': status == 'pending' ? null : '2026-12-12T07:30:00Z',
  'supervisor_id': status == 'approved' ? 3 : null,
  'supervisor_name_ar': status == 'approved' ? 'د. سامي' : '',
  'supervisor_name_en': status == 'approved' ? 'Dr Sami' : '',
  'grade_value': gradeValue,
  'grade_code': gradeCode,
  'comment': comment,
  'approved_at': status == 'approved' ? '2026-12-12T09:00:00Z' : null,
  'returned_at': null,
  'media_ids': media,
};

/// A case of GET /cases/{id}/: [first] (step 1, approved) and [step] (step 2, submitted).
Map<String, Object?> caseDetailJson({
  Map<String, Object?>? first,
  Map<String, Object?>? step,
  String caseStatus = 'open',
  bool? readyToComplete,
}) {
  final steps = [
    first ?? stepJson(id: 20, order: 1, status: 'approved', gradeValue: '8.00'),
    step ?? stepJson(),
  ];
  return <String, Object?>{
    'case': {
      'id': 9,
      'work_card_id': 4,
      'student_id': 7,
      'course_id': 2,
      'patient_id': 51,
      'case_type_id': 1,
      'clinic_id': 4,
      'tooth': 36,
      'referral_id': 12,
      'exercise_no': 1,
      'status': caseStatus,
      'completed_by_id': caseStatus == 'completed' ? 3 : null,
      'completed_at': caseStatus == 'completed' ? '2026-12-12T10:00:00Z' : null,
      'created_at': '2026-12-10T08:00:00Z',
    },
    'steps': steps,
    'ready_to_complete':
        readyToComplete ??
        (caseStatus == 'open' && steps.every((s) => s['status'] == 'approved')),
  };
}

CaseDetail aCase({
  Map<String, Object?>? first,
  Map<String, Object?>? step,
  String caseStatus = 'open',
  bool? readyToComplete,
}) => CaseDetail.fromJson(
  caseDetailJson(
    first: first,
    step: step,
    caseStatus: caseStatus,
    readyToComplete: readyToComplete,
  ),
);

Map<String, Object?> patientRecordJson({bool withAlert = true}) =>
    <String, Object?>{
      'alerts': [
        if (withAlert)
          {'item_id': 1, 'question': 'حساسية دوائية', 'details': 'بنسلين'},
      ],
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

PatientRecord aPatientRecord({bool withAlert = true}) =>
    PatientRecord.fromJson(patientRecordJson(withAlert: withAlert));

Map<String, Object?> photoJson({int id = 80}) => <String, Object?>{
  'id': id,
  'kind': 'photo',
  'patient_id': 51,
  'uploaded_by_id': 7,
  'owner': {'kind': 'step', 'object_id': 21},
  'taken_at': null,
  'has_thumbnail': true,
  'url': 'https://storage.test/photo-$id.jpg',
  'thumbnail_url': 'https://storage.test/photo-$id-thumb.jpg',
  'expires_at': '2026-12-12T08:00:00Z',
};

/// The lookups naming the case type and holding the three grading schemes.
Lookups stepLookups({
  List<GradingScheme> schemes = const [
    numericScheme,
    codeScheme,
    passFailScheme,
  ],
}) => Lookups(
  version: 1,
  departments: const [],
  caseTypes: const [
    CaseType(id: 1, name: 'معالجة لبية', kind: CaseKind.clinical),
  ],
  treatmentTypes: const [],
  toothCodes: const [],
  medicalHistoryItems: const [],
  softTissueSites: const [],
  indexDefinitions: const [],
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
  gradingSchemes: schemes,
);

/// One `CaseToComplete` of GET /cases/to-complete/.
Map<String, Object?> caseToCompleteJson({
  int id = 9,
  String patientName = 'سامر الخطيب',
  int? tooth = 36,
}) => <String, Object?>{
  'id': id,
  'clinic_id': 4,
  'patient_id': 51,
  'patient_name': patientName,
  'patient_file_no': '2026-000051',
  'student_id': 7,
  'student_name_ar': 'ليلى حداد',
  'student_name_en': 'Layla Haddad',
  'tooth': tooth,
  'last_step_id': 21,
  'approved_at': '2026-12-20T09:00:00Z',
};

CaseToComplete caseToComplete({
  int id = 9,
  String patientName = 'سامر الخطيب',
  int? tooth = 36,
}) => CaseToComplete.fromJson(
  caseToCompleteJson(id: id, patientName: patientName, tooth: tooth),
);

/// A [StepReviewRepository] in memory. [error] is thrown by the call named in [failing]
/// (every call when [failing] is null). Approve, return and complete change the stored
/// case the way the server does.
class FakeStepReviewRepository implements StepReviewRepository {
  FakeStepReviewRepository({CaseDetail? detail, PatientRecord? patient})
    : stored = detail ?? aCase(),
      patientRecord = patient ?? aPatientRecord();

  CaseDetail stored;
  PatientRecord patientRecord;
  Object? error;
  String? failing;
  int caseLoads = 0;
  final approved = <(int, StepApproveRequest)>[];
  final returned = <(int, String)>[];
  final completed = <int>[];

  /// What `cases/to-complete/` answers, and how often it was asked.
  List<CaseToComplete> toComplete = [caseToComplete()];
  int toCompleteLoads = 0;

  @override
  Future<List<CaseToComplete>> casesToComplete() {
    toCompleteLoads++;
    return _answer('toComplete', () => toComplete);
  }

  Future<T> _answer<T>(String call, T Function() value) async {
    if (error case final error? when failing == null || failing == call) {
      throw error;
    }
    return value();
  }

  CaseStep _change(int stepId, CaseStep Function(CaseStep step) change) {
    final steps = [
      for (final s in stored.steps) s.id == stepId ? change(s) : s,
    ];
    stored = stored.copyWith(
      steps: steps,
      readyToComplete: steps.every((s) => s.status == StepStatus.approved),
    );
    return steps.firstWhere((s) => s.id == stepId);
  }

  @override
  Future<CaseDetail> caseDetail(int caseId) {
    caseLoads++;
    return _answer('case', () => stored);
  }

  @override
  Future<PatientRecord> patient(int id) =>
      _answer('patient', () => patientRecord);

  @override
  Future<MediaLinks> media(int id) =>
      _answer('media', () => MediaLinks.fromJson(photoJson(id: id)));

  @override
  Future<CaseStep> approve(int stepId, StepApproveRequest request) =>
      _answer('approve', () {
        approved.add((stepId, request));
        return _change(
          stepId,
          (s) => s.copyWith(
            status: StepStatus.approved,
            gradeValue: request.gradeValue,
            gradeCode: request.gradeCode,
          ),
        );
      });

  @override
  Future<CaseStep> returnToStudent(int stepId, String comment) =>
      _answer('return', () {
        returned.add((stepId, comment));
        return _change(
          stepId,
          (s) => s.copyWith(status: StepStatus.returned, comment: comment),
        );
      });

  /// The X-rays the supervisor added: (step, media).
  final xraysAdded = <(int, int)>[];

  @override
  Future<CaseStep> addXray(int stepId, int mediaId) => _answer('addXray', () {
    xraysAdded.add((stepId, mediaId));
    return _change(
      stepId,
      (s) => s.copyWith(mediaIds: {...s.mediaIds, mediaId}.toList()),
    );
  });

  @override
  Future<CaseDetail> complete(int caseId) => _answer('complete', () {
    completed.add(caseId);
    return stored = stored.copyWith(
      caseRecord: stored.caseRecord.copyWith(status: CaseStatus.completed),
      readyToComplete: false,
    );
  });
}

/// A [LookupsRepository] whose [refresh] gives [refreshed] (the server's newer lists).
class FakeLookupsRepository implements LookupsRepository {
  FakeLookupsRepository(this.current, {Lookups? refreshed})
    : refreshed = refreshed ?? current;

  Lookups current;
  final Lookups refreshed;
  int refreshes = 0;

  @override
  Future<Lookups> load() async => current;

  @override
  Future<Lookups> refresh() async {
    refreshes++;
    return current = refreshed;
  }
}

List<Override> stepReviewOverrides(
  FakeStepReviewRepository repository, {
  LookupsRepository? lookups,
}) => [
  stepReviewRepositoryProvider.overrideWithValue(repository),
  lookupsRepositoryProvider.overrideWithValue(
    lookups ?? FakeLookupsRepository(stepLookups()),
  ),
  lookupsProvider.overrideWith(
    (ref) => ref.watch(lookupsRepositoryProvider).load(),
  ),
];

ProviderContainer stepReviewContainer(
  FakeStepReviewRepository repository, {
  LookupsRepository? lookups,
}) => ProviderContainer(
  overrides: stepReviewOverrides(repository, lookups: lookups),
);
