import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/uploads/media_picker.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/features/student/cases/model/cases_repository.dart';
import 'package:spu_dental/features/student/cases/model/step_photos.dart';
import 'package:spu_dental/features/student/cases/viewmodel/cases_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/lookups.dart';
import 'package:spu_dental/shared/models/patients.dart';
import 'package:spu_dental/shared/models/workcards.dart';

/// One `Step` of a case as the API sends it.
Map<String, Object?> stepJson({
  int id = 21,
  int order = 2,
  String status = 'pending',
  String nameAr = 'تحضير القناة',
  String nameEn = 'Canal preparation',
  bool photo = true,
  bool xray = false,
  String note = '',
  String comment = '',
  String? gradeValue,
  String gradeCode = '',
  List<int> media = const [],
  String supervisorAr = 'د. سامي',
  String supervisorEn = 'Dr Sami',
}) => <String, Object?>{
  'id': id,
  'case_id': 9,
  'order': order,
  'name_ar': nameAr,
  'name_en': nameEn,
  'status': status,
  'photo_required': photo,
  'xray_required': xray,
  'grading_scheme_id': 1,
  'student_id': status == 'pending' ? null : 7,
  'note': note,
  'submitted_at': status == 'pending' ? null : '2026-12-12T07:30:00Z',
  'supervisor_id': status == 'approved' || status == 'returned' ? 3 : null,
  'supervisor_name_ar': status == 'approved' || status == 'returned'
      ? supervisorAr
      : '',
  'supervisor_name_en': status == 'approved' || status == 'returned'
      ? supervisorEn
      : '',
  'grade_value': gradeValue,
  'grade_code': gradeCode,
  'comment': comment,
  'approved_at': status == 'approved' ? '2026-12-12T09:00:00Z' : null,
  'returned_at': status == 'returned' ? '2026-12-12T09:00:00Z' : null,
  'media_ids': media,
};

Map<String, Object?> approvedStepJson({
  int id = 20,
  int order = 1,
  String? gradeValue = '8.50',
  String gradeCode = '',
  String supervisorAr = 'د. سامي',
  String supervisorEn = 'Dr Sami',
}) => stepJson(
  id: id,
  order: order,
  status: 'approved',
  nameAr: 'فتح الحجرة',
  nameEn: 'Access cavity',
  gradeValue: gradeValue,
  gradeCode: gradeCode,
  supervisorAr: supervisorAr,
  supervisorEn: supervisorEn,
  media: const [70],
);

Map<String, Object?> returnedStepJson() => stepJson(
  status: 'returned',
  note: 'تم التحضير',
  comment: 'الصورة غير واضحة، أعد التصوير',
  media: const [80],
);

/// GET /cases/9/: tooth 36 of patient 51, step 1 approved and [second] after it.
Map<String, Object?> caseJson({
  Map<String, Object?>? first,
  Map<String, Object?>? second,
  String status = 'open',
}) {
  final steps = [first ?? approvedStepJson(), second ?? stepJson()];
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
      'status': status,
      'completed_by_id': status == 'completed' ? 3 : null,
      'completed_at': status == 'completed' ? '2026-12-12T10:00:00Z' : null,
      'created_at': '2026-12-10T08:00:00Z',
    },
    'steps': steps,
    'ready_to_complete':
        status == 'open' && steps.every((s) => s['status'] == 'approved'),
  };
}

CaseDetail aCase({
  Map<String, Object?>? first,
  Map<String, Object?>? second,
  String status = 'open',
}) =>
    CaseDetail.fromJson(caseJson(first: first, second: second, status: status));

Map<String, Object?> patientJson() => <String, Object?>{
  'alerts': [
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

Lookups caseLookups() => const Lookups(
  version: 1,
  departments: [],
  caseTypes: [CaseType(id: 1, name: 'معالجة لبية', kind: CaseKind.clinical)],
  treatmentTypes: [],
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

/// The API as the case screens see it: a submitted step changes as the server changes it.
class FakeCasesRepository implements CasesRepository {
  FakeCasesRepository([CaseDetail? detail]) : stored = detail ?? aCase();

  CaseDetail stored;

  /// Thrown by the call of the same name (`case`, `patient`, `submit`).
  final errors = <String, Object>{};

  /// Holds a submit until completed.
  Completer<void>? gate;

  int caseLoads = 0;
  final submitted = <(int, StepSubmitRequest)>[];

  T _answer<T>(String call, T Function() value) {
    if (errors[call] case final error?) throw error;
    return value();
  }

  @override
  Future<CaseDetail> caseDetail(int caseId) async {
    caseLoads++;
    return _answer('case', () => stored);
  }

  @override
  Future<PatientRecord> patient(int id) async =>
      _answer('patient', () => PatientRecord.fromJson(patientJson()));

  @override
  Future<CaseStep> submitStep(int stepId, StepSubmitRequest request) async {
    submitted.add((stepId, request));
    await gate?.future;
    return _answer('submit', () {
      final steps = [
        for (final s in stored.steps)
          s.id == stepId
              ? s.copyWith(
                  status: StepStatus.submitted,
                  note: request.note,
                  mediaIds: [...s.mediaIds, ...?request.mediaIds],
                )
              : s,
      ];
      stored = stored.copyWith(steps: steps);
      return steps.firstWhere((s) => s.id == stepId);
    });
  }
}

/// The upload queue as a step sees it: a test moves each image with [setState].
class FakeStepPhotos implements StepPhotos {
  /// What the next pick does: queue an image (true), cancel (false), or throw this.
  Object next = true;

  final picks = <({MediaSource source, UploadKind kind, int patientId})>[];
  final retried = <int>[];
  final removed = <int>[];

  /// The media ids the queue need not keep.
  final released = <int>{};

  @override
  Future<void> release(List<int> mediaIds) async => released.addAll(mediaIds);

  final _items = <int, List<UploadItem>>{};
  final _changes = StreamController<int>.broadcast();
  int _id = 0;

  void setState(int id, UploadState state, {int? mediaId}) {
    for (final MapEntry(key: stepId, value: items) in _items.entries) {
      final index = items.indexWhere((i) => i.id == id);
      if (index < 0) continue;
      items[index] = _item(id, items[index].kind, state, mediaId);
      _changes.add(stepId);
    }
  }

  /// An image already in the queue of [stepId] when the screen opens.
  int seed(
    int stepId,
    UploadState state, {
    UploadKind kind = UploadKind.photo,
    int? mediaId,
  }) {
    final item = _item(++_id, kind, state, mediaId);
    (_items[stepId] ??= []).add(item);
    return item.id;
  }

  static UploadItem _item(
    int id,
    UploadKind kind,
    UploadState state,
    int? mediaId,
  ) => UploadItem(
    id: id,
    kind: kind,
    patientId: 51,
    state: state,
    attempts: 0,
    mediaId: mediaId,
    localPath: '/app/uploads/$id.jpg',
  );

  @override
  Future<UploadItem?> pick({
    required int stepId,
    required int patientId,
    required UploadKind kind,
    required MediaSource source,
  }) async {
    picks.add((source: source, kind: kind, patientId: patientId));
    final next = this.next;
    if (next == false) return null;
    if (next != true) throw next;
    final item = _item(++_id, kind, UploadState.pending, null);
    (_items[stepId] ??= []).add(item);
    _changes.add(stepId);
    return item;
  }

  /// The sensor images attached: bytes, step, patient.
  final attached = <(List<int>, int, int)>[];

  @override
  Future<UploadItem?> attachXray(
    Uint8List bytes, {
    required int stepId,
    required int patientId,
  }) async {
    attached.add((bytes, stepId, patientId));
    final item = _item(++_id, UploadKind.xray, UploadState.pending, null);
    (_items[stepId] ??= []).add(item);
    _changes.add(stepId);
    return item;
  }

  @override
  Stream<List<UploadItem>> watch(int stepId) async* {
    yield List.of(_items[stepId] ?? const []);
    yield* _changes.stream
        .where((id) => id == stepId)
        .map((_) => List.of(_items[stepId] ?? const []));
  }

  @override
  Future<void> retry(int id) async {
    retried.add(id);
    setState(id, UploadState.pending);
  }

  /// As in the queue: an uploaded image stays in it.
  @override
  Future<void> remove(int id) async {
    removed.add(id);
    for (final MapEntry(key: stepId, value: items) in _items.entries) {
      items.removeWhere((i) => i.id == id && !i.isUploaded);
      _changes.add(stepId);
    }
  }
}

List<Override> casesOverrides(
  CasesRepository repository,
  StepPhotos photos, {
  bool lookupsFail = false,
}) => [
  casesRepositoryProvider.overrideWithValue(repository),
  stepPhotosProvider.overrideWithValue(photos),
  lookupsProvider.overrideWith(
    (ref) => lookupsFail
        ? Future<Lookups>.error(StateError('offline'))
        : caseLookups(),
  ),
];
