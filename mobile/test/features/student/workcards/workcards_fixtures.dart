import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/l10n/locale_controller.dart';
import 'package:spu_dental/features/student/workcards/model/work_cards_repository.dart';
import 'package:spu_dental/features/student/workcards/viewmodel/work_cards_providers.dart';
import 'package:spu_dental/shared/lookups/lookups_providers.dart';
import 'package:spu_dental/shared/models/lookups.dart';
import 'package:spu_dental/shared/models/workcards.dart';

import '../../../shared/lookups/lookups_fixtures.dart';

/// Case type 1 is named, case type 2 is named, case type 9 is not in the lookups.
Lookups workcardsLookups() => Lookups.fromJson({
  ...lookupsBody(3),
  'case_types': [
    {'id': 1, 'name': 'معالجة لبية أمامية', 'kind': 'clinical'},
    {'id': 2, 'name': 'معالجة لبية خلفية', 'kind': 'clinical'},
  ],
});

Map<String, Object?> cardJson({int id = 11, String cardNo = 'E-401'}) => {
  'id': id,
  'enrollment_id': 3,
  'student_id': 7,
  'course_id': 5,
  'term_id': 2,
  'card_no': cardNo,
  'course_name_ar': 'مداواة لبية سريرية',
  'course_name_en': 'Clinical Endodontics',
  'term_name': '2026-2027 Fall',
};

/// Card progress: case type 1 is 2 of 3, case type 2 is 1 of 1, case type 9 is 0 of 2.
Map<String, Object?> progressJson() => {
  'items': [
    {'case_type_id': 1, 'completed': 2, 'required': 3},
    {'case_type_id': 2, 'completed': 1, 'required': 1},
    {'case_type_id': 9, 'completed': 0, 'required': 2},
  ],
  'completed': 3,
  'required': 6,
};

Map<String, Object?> listItemJson({int id = 11, String cardNo = 'E-401'}) => {
  'card': cardJson(id: id, cardNo: cardNo),
  'progress': progressJson(),
};

/// Card 12 of a course with no required cases, such as the default Diagnosis course: nothing
/// required, and [completed] cases of case type 1 done.
Map<String, Object?> noRequirementJson({int completed = 0}) => {
  'card': cardJson(id: 12, cardNo: 'D-501'),
  'progress': {
    'items': [
      if (completed > 0) {'case_type_id': 1, 'completed': completed, 'required': 0},
    ],
    'completed': completed,
    'required': 0,
  },
};

Map<String, Object?> stepJson({
  required int id,
  required int order,
  required String status,
  String nameAr = 'فتح الحجرة',
  String nameEn = 'Access opening',
  String? gradeValue,
  String? gradeCode = '',
}) => {
  'id': id,
  'case_id': 21,
  'order': order,
  'name_ar': nameAr,
  'name_en': nameEn,
  'status': status,
  'photo_required': false,
  'xray_required': false,
  'grading_scheme_id': 1,
  'student_id': 7,
  'note': '',
  'submitted_at': null,
  'supervisor_id': status == 'approved' ? 4 : null,
  'supervisor_name_ar': status == 'approved' ? 'د. سامي' : '',
  'supervisor_name_en': status == 'approved' ? 'Dr Sami' : '',
  'grade_value': gradeValue,
  'grade_code': gradeCode,
  'comment': '',
  'approved_at': status == 'approved' ? '2026-12-01T10:00:00Z' : null,
  'returned_at': null,
  'media_ids': <int>[],
};

Map<String, Object?> caseJson({
  required int id,
  required int caseTypeId,
  required String status,
  required List<Map<String, Object?>> steps,
  int? tooth = 11,
  int exerciseNo = 1,
}) => {
  'case': {
    'id': id,
    'work_card_id': 11,
    'student_id': 7,
    'course_id': 5,
    'patient_id': 30,
    'case_type_id': caseTypeId,
    'clinic_id': 2,
    'tooth': tooth,
    'referral_id': null,
    'exercise_no': exerciseNo,
    'status': status,
    'completed_by_id': null,
    'completed_at': null,
    'created_at': '2026-11-20T09:00:00Z',
  },
  'steps': steps,
  'ready_to_complete': false,
};

/// Card 11 with a completed case (two graded steps, one by number and one by code) and an
/// open case (one step approved without a grade, one returned).
Map<String, Object?> detailJson() => {
  'card': cardJson(),
  'progress': progressJson(),
  'cases': [
    caseJson(
      id: 21,
      caseTypeId: 1,
      status: 'completed',
      steps: [
        // Out of order on purpose: grades are listed by step order.
        stepJson(
          id: 2,
          order: 2,
          status: 'approved',
          nameAr: 'التحضير',
          nameEn: 'Shaping',
          gradeCode: 'B',
        ),
        stepJson(id: 1, order: 1, status: 'approved', gradeValue: '8.50'),
      ],
    ),
    caseJson(
      id: 22,
      caseTypeId: 9,
      status: 'open',
      tooth: null,
      exerciseNo: 2,
      steps: [
        stepJson(id: 3, order: 1, status: 'approved'),
        stepJson(id: 4, order: 2, status: 'returned', gradeValue: '4'),
      ],
    ),
  ],
};

/// A [WorkCardsRepository] whose answers the test sets. A [Completer] in [listAnswer] or
/// [detailAnswer] keeps the screen loading until the test completes it; [listFailure] and
/// [detailFailure], when set, are thrown instead.
class FakeWorkCardsRepository implements WorkCardsRepository {
  FakeWorkCardsRepository({List<Map<String, Object?>>? list, Map<String, Object?>? detail})
    : listAnswer = Future.value(list ?? [listItemJson()]),
      detailAnswer = Future.value(detail ?? detailJson());

  Future<List<Map<String, Object?>>> listAnswer;
  Future<Map<String, Object?>> detailAnswer;
  Object? listFailure;
  Object? detailFailure;
  int listCalls = 0;
  final List<int> detailCalls = [];

  @override
  Future<List<WorkCardListItem>> list() async {
    listCalls++;
    if (listFailure case final failure?) throw failure;
    return [for (final item in await listAnswer) WorkCardListItem.fromJson(item)];
  }

  @override
  Future<WorkCardDetail> detail(int id) async {
    detailCalls.add(id);
    if (detailFailure case final failure?) throw failure;
    return WorkCardDetail.fromJson(await detailAnswer);
  }
}

/// The overrides of a work cards test: [repository], the lookups (or a failure when
/// [lookupsFail]) and the app language [locale].
List<Override> workcardsOverrides(
  FakeWorkCardsRepository repository, {
  bool lookupsFail = false,
  Locale locale = const Locale('ar'),
}) => [
  workCardsRepositoryProvider.overrideWithValue(repository),
  lookupsProvider.overrideWith(
    (ref) => lookupsFail ? Future<Lookups>.error(StateError('offline')) : workcardsLookups(),
  ),
  appLocaleProvider.overrideWithValue(locale),
];
