import 'dart:async';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/core/connectivity/connectivity_provider.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/db/database_provider.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/features/student/diagnosis/model/diagnosis_form.dart';
import 'package:spu_dental/features/student/diagnosis/model/diagnosis_repository.dart';
import 'package:spu_dental/features/student/diagnosis/model/diagnosis_xrays.dart';
import 'package:spu_dental/features/student/diagnosis/viewmodel/diagnosis_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/lookups.dart';
import 'package:spu_dental/shared/models/media.dart';
import 'package:spu_dental/shared/models/patients.dart';

import '../../../core/api/test_tokens.dart';
import '../../../shared/clinical/clinical_fixtures.dart';

export '../../../core/api/test_tokens.dart';

/// The student who is logged in.
const studentId = 7;
const patientId = 51;
const diagnosisId = 12;
const clinicId = 4;

/// Allergy (alert, yes / no with details), diabetes (alert, yes / no), smoking (yes / no)
/// and medications (alert, a text).
const allergy = MedicalHistoryItem(
  id: 1,
  question: 'حساسية دوائية',
  answerType: AnswerType.yesNoDetails,
  isAlert: true,
);
const diabetes = MedicalHistoryItem(
  id: 2,
  question: 'سكري',
  answerType: AnswerType.yesNo,
  isAlert: true,
);
const smoking = MedicalHistoryItem(
  id: 3,
  question: 'تدخين',
  answerType: AnswerType.yesNo,
  isAlert: false,
);
const medications = MedicalHistoryItem(
  id: 4,
  question: 'أدوية مميعة',
  answerType: AnswerType.text,
  isAlert: true,
);

/// The lookups of every test: the default index set, whose first site (id 1) is
/// configured to 0–2 instead of 0–3.
final wizardLookups = Lookups(
  version: 1,
  departments: const [NamedItem(id: 3, name: 'المداواة اللبية')],
  caseTypes: const [],
  treatmentTypes: const [
    TreatmentType(id: 10, name: 'معالجة لبية', departmentId: 3, caseTypeId: 1),
    TreatmentType(id: 11, name: 'إعادة معالجة', departmentId: 3, caseTypeId: 2),
  ],
  toothCodes: toothCodes,
  medicalHistoryItems: const [allergy, diabetes, smoking, medications],
  softTissueSites: const [
    NamedItem(id: 1, name: 'اللسان'),
    NamedItem(id: 2, name: 'اللثة'),
  ],
  indexDefinitions: [
    defaultIndexDefinitions.first.copyWith(maxScore: 2),
    ...defaultIndexDefinitions.skip(1),
  ],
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

/// A diagnosis as GET /diagnoses/{id}/ sends it: a new draft, or every section filled.
Map<String, Object?> diagnosisJson({
  int id = diagnosisId,
  String status = 'draft',
  bool filled = false,
  List<int> xrays = const [],
  String comment = '',
}) => <String, Object?>{
  'id': id,
  'patient_id': patientId,
  'student_id': studentId,
  'clinic_id': clinicId,
  'status': status,
  'version': 1,
  'previous_id': null,
  'supervisor_id': null,
  'chief_complaint': filled ? 'ألم في الرحى السفلية' : '',
  'medical_history': [
    if (filled) ...[
      {'item_id': 1, 'answer': 'yes', 'details': 'بنسلين'},
      {'item_id': 2, 'answer': 'no', 'details': ''},
      {'item_id': 3, 'answer': 'no', 'details': ''},
      {'item_id': 4, 'answer': '', 'details': ''},
    ],
  ],
  'tooth_findings': [
    if (filled) ...[
      {'tooth': 36, 'code_id': 1},
      {'tooth': 36, 'code_id': 2},
    ],
  ],
  'soft_tissue_findings': [
    if (filled) ...[
      {'site_id': 1, 'is_normal': true, 'note': ''},
      {'site_id': 2, 'is_normal': false, 'note': 'التهاب'},
    ],
  ],
  'soft_tissue_notes': '',
  'index_scores': [
    if (filled) {'definition_id': 1, 'score': 2},
  ],
  'xray_findings': filled ? 'آفة ذروية على 36' : '',
  'xray_media_ids': xrays,
  'diagnosis_text': filled ? 'التهاب لب غير ردود' : '',
  'plan_items': [
    if (filled)
      {
        'id': 5,
        'treatment_type_id': 10,
        'department_id': 3,
        'teeth': [36],
        'note': '',
        'status': 'planned',
      },
  ],
  'return_comment': comment,
  'created_at': '2026-12-20T08:00:00Z',
  'submitted_at': null,
  'returned_at': null,
  'approved_at': null,
};

Diagnosis aDiagnosis({
  int id = diagnosisId,
  String status = 'draft',
  bool filled = false,
  List<int> xrays = const [],
  String comment = '',
}) => Diagnosis.fromJson(
  diagnosisJson(
    id: id,
    status: status,
    filled: filled,
    xrays: xrays,
    comment: comment,
  ),
);

/// A form that can be submitted.
DiagnosisForm completeForm() =>
    DiagnosisForm.fromDiagnosis(aDiagnosis(filled: true))
        .copyWith(supervisorId: 3);

DiagnosisForm emptyForm() => DiagnosisForm.fromDiagnosis(aDiagnosis());

Map<String, Object?> patientRecordJson({
  List<Map<String, Object?>> alerts = const [],
}) => <String, Object?>{
  'alerts': alerts,
  'patient': {
    'id': patientId,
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

/// The alert the server has for the patient before this diagnosis answers it.
const recordedAlert = MedicalAlert(
  itemId: 1,
  question: 'حساسية دوائية',
  details: 'بنسلين',
);

PatientRecord aPatient({bool withAlert = false}) => PatientRecord.fromJson(
  patientRecordJson(alerts: [if (withAlert) recordedAlert.toJson()]),
);

Map<String, Object?> mediaJson(int id) => <String, Object?>{
  'id': id,
  'kind': 'xray',
  'patient_id': patientId,
  'uploaded_by_id': 7,
  'owner': null,
  'taken_at': null,
  'has_thumbnail': true,
  'url': 'https://storage.test/xray-$id.jpg',
  'thumbnail_url': 'https://storage.test/xray-$id-thumb.jpg',
  'expires_at': '2026-12-21T10:00:00Z',
};

/// A [DiagnosisRepository] in memory. [error] is thrown by the call named in [failing]
/// (every call when null). Saving replaces the sections sent and gives new plan items an
/// id, as the server does. With [loseAnswer] the server does the work but its answer never
/// arrives.
class FakeDiagnosisRepository implements DiagnosisRepository {
  FakeDiagnosisRepository({
    Diagnosis? diagnosis,
    PatientRecord? patient,
    this.supervisorList = const [
      DiagnosisSupervisor(
        id: 3,
        nameAr: 'د. ليلى حداد',
        nameEn: 'Dr Layla Haddad',
      ),
      DiagnosisSupervisor(id: 8, nameAr: 'د. عمر ناصر', nameEn: ''),
    ],
  }) : stored = diagnosis ?? aDiagnosis(),
       record = patient ?? aPatient();

  Diagnosis stored;
  PatientRecord record;
  List<DiagnosisSupervisor> supervisorList;

  Object? error;
  String? failing;

  /// The call whose answer is lost on the way back, once.
  String? loseAnswer;

  /// Holds [submit] until completed.
  Completer<void>? gate;

  /// Holds [save] until completed.
  Completer<void>? saveGate;

  /// Every call in order, for example `save 12`.
  final calls = <String>[];
  final saved = <DraftUpdateRequest>[];
  int _nextPlanId = 100;

  Future<T> _answer<T>(
    String name,
    Object? argument,
    T Function() value,
  ) async {
    calls.add('$name $argument');
    if (error case final error? when failing == null || failing == name) {
      throw error;
    }
    final answer = value();
    if (loseAnswer == name) {
      loseAnswer = null;
      throw const ApiError(code: ApiError.timeout);
    }
    return answer;
  }

  /// No connection from now on, until [online].
  void offline() {
    failing = null;
    error = const ApiError(code: ApiError.networkError);
  }

  void online() => error = null;

  @override
  Future<Diagnosis> open(int patientId) =>
      _answer('open', patientId, () => stored);

  @override
  Future<Diagnosis> diagnosis(int id) => _answer('diagnosis', id, () => stored);

  @override
  Future<PatientRecord> patient(int id) => _answer('patient', id, () => record);

  @override
  Future<Diagnosis> save(int id, DraftUpdateRequest changes) async {
    saved.add(changes);
    await saveGate?.future;
    return _answer(
      'save',
      id,
      () => stored = stored.copyWith(
        chiefComplaint: changes.chiefComplaint ?? stored.chiefComplaint,
        medicalHistory: changes.medicalHistory ?? stored.medicalHistory,
        toothFindings: changes.toothFindings ?? stored.toothFindings,
        softTissueFindings:
            changes.softTissueFindings ?? stored.softTissueFindings,
        softTissueNotes: changes.softTissueNotes ?? stored.softTissueNotes,
        indexScores: changes.indexScores ?? stored.indexScores,
        xrayFindings: changes.xrayFindings ?? stored.xrayFindings,
        xrayMediaIds: changes.xrayMediaIds ?? stored.xrayMediaIds,
        diagnosisText: changes.diagnosisText ?? stored.diagnosisText,
        planItems: [
          for (final item in changes.planItems!)
            PlanItem(
              id: item.id ?? _nextPlanId++,
              treatmentTypeId: item.treatmentTypeId,
              departmentId: 3,
              teeth: item.teeth ?? const [],
              note: item.note,
              status: PlanItemStatus.planned,
            ),
        ],
      ),
    );
  }

  @override
  Future<Diagnosis> submit(int id, int supervisorId) async {
    await gate?.future;
    return _answer(
      'submit',
      (id, supervisorId),
      () => stored = stored.copyWith(
        status: DiagnosisStatus.submitted,
        supervisorId: supervisorId,
        returnComment: '',
      ),
    );
  }

  @override
  Future<List<DiagnosisSupervisor>> supervisors(int id) =>
      _answer('supervisors', id, () => supervisorList);

  @override
  Future<MediaLinks> media(int id) =>
      _answer('media', id, () => MediaLinks.fromJson(mediaJson(id)));
}

/// The upload queue as the wizard sees it: picking queues an item, and a test moves it
/// through its upload states with [setState].
class FakeDiagnosisXrays implements DiagnosisXrays {
  /// What the next pick does: queue an image (true), cancel (false), or throw this.
  Object next = true;

  /// Holds [pick] until completed.
  Completer<void>? gate;

  final picks = <(MediaSource, int, int)>[];
  final retried = <int>[];
  final removed = <int>[];

  final List<UploadItem> items = [];
  late final StreamController<List<UploadItem>> _controller =
      StreamController<List<UploadItem>>.broadcast(onListen: _emit);

  void _emit() => _controller.add(List.unmodifiable(items));

  static UploadItem item(int id, UploadState state, {int? mediaId}) =>
      UploadItem(
        id: id,
        kind: UploadKind.xray,
        patientId: patientId,
        state: state,
        attempts: state == UploadState.pending ? 0 : 1,
        mediaId: mediaId,
        localPath: '/app/uploads/$id.jpg',
      );

  /// Moves X-ray [id] to [state] (with the server's [mediaId] once uploaded).
  void setState(int id, UploadState state, {int? mediaId}) {
    items[items.indexWhere((i) => i.id == id)] = item(
      id,
      state,
      mediaId: mediaId,
    );
    _emit();
  }

  @override
  Future<UploadItem?> pick(
    MediaSource source, {
    required int diagnosisId,
    required int patientId,
  }) async {
    picks.add((source, diagnosisId, patientId));
    await gate?.future;
    final next = this.next;
    if (next == false) return null;
    if (next != true) throw next;
    final picked = item(items.length + 1, UploadState.pending);
    items.add(picked);
    _emit();
    return picked;
  }

  /// The sensor images attached: bytes, diagnosis, patient.
  final attached = <(List<int>, int, int)>[];

  @override
  Future<UploadItem?> attach(
    Uint8List bytes, {
    required int diagnosisId,
    required int patientId,
  }) async {
    attached.add((bytes, diagnosisId, patientId));
    final next = this.next;
    if (next is Exception) throw next;
    final queued = item(items.length + 1, UploadState.pending);
    items.add(queued);
    _emit();
    return queued;
  }

  @override
  Stream<List<UploadItem>> watch(int diagnosisId) => _controller.stream;

  @override
  Future<void> retry(int id) async {
    retried.add(id);
    setState(id, UploadState.pending);
  }

  @override
  Future<void> remove(int id) async {
    removed.add(id);
    items.removeWhere((i) => i.id == id && !i.isUploaded);
    _emit();
  }

  /// The media ids the queue need not keep.
  final released = <int>{};

  @override
  Future<void> release(List<int> mediaIds) async => released.addAll(mediaIds);
}

/// The connection as the phone reports it: [current] first, then each [change].
class FakeConnectivity implements ConnectivitySource {
  FakeConnectivity([this.current = ConnectivityStatus.online]);

  ConnectivityStatus current;
  final _changes = StreamController<ConnectivityStatus>.broadcast();

  void change(ConnectivityStatus status) {
    current = status;
    _changes.add(status);
  }

  @override
  Stream<ConnectivityStatus> watch() async* {
    yield current;
    yield* _changes.stream;
  }
}

/// The wizard on fakes, with a new local database in memory unless [database] is given.
/// Drafts are not sent on their own before [syncDelay], so a test decides when.
List<Override> diagnosisOverrides(
  FakeDiagnosisRepository repository,
  FakeDiagnosisXrays xrays, {
  AppDatabase? database,
  FakeConnectivity? connectivity,
  TokenStore? tokens,
  Duration syncDelay = const Duration(hours: 1),
}) => [
  diagnosisRepositoryProvider.overrideWithValue(repository),
  diagnosisXraysProvider.overrideWithValue(xrays),
  lookupsProvider.overrideWith((ref) async => wizardLookups),
  if (database != null)
    appDatabaseProvider.overrideWithValue(database)
  else
    appDatabaseProvider.overrideWith((ref) {
      final db = AppDatabase(NativeDatabase.memory());
      ref.onDispose(db.close);
      return db;
    }),
  connectivitySourceProvider.overrideWithValue(
    connectivity ?? FakeConnectivity(),
  ),
  tokenStoreProvider.overrideWithValue(
    tokens ?? InMemoryTokenStore(tokensOf(studentId)),
  ),
  draftSyncDelayProvider.overrideWithValue(syncDelay),
];
