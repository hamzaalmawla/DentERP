import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/features/supervisor/chairs_now/model/chairs_now_repository.dart';
import 'package:spu_dental/features/supervisor/chairs_now/viewmodel/chairs_now_providers.dart';
import 'package:spu_dental/shared/models/clinics.dart';
import 'package:spu_dental/shared/models/scheduling.dart';

/// The phone's "now" in every test: Monday 14 December 2026, 10:00.
final testNow = DateTime(2026, 12, 14, 10);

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

MyClinic clinic({
  int id = 4,
  String number = '2',
  String name = 'عيادة اللبية',
  String type = 'treatment',
}) => MyClinic.fromJson(
  clinicJson(id: id, number: number, name: name, type: type),
);

Map<String, Object?> boardStudentJson({
  int id = 7,
  String nameAr = 'ليلى حداد',
  String nameEn = 'Layla Haddad',
}) => <String, Object?>{
  'id': id,
  'name_ar': nameAr,
  'name_en': nameEn,
  'university_id': '2021$id',
};

/// When Layla and Omar were seated at chair C2 (UTC, as the API sends it).
const seatedAtJson = '2026-12-14T06:40:00Z';

Map<String, Object?> chairNowJson({
  int id = 11,
  int number = 1,
  String state = 'available',
  List<Map<String, Object?>> students = const [],
  String? seatedAt,
  String statusReason = '',
  String? statusSince,
  String faultNameAr = '',
  String faultNameEn = '',
}) => <String, Object?>{
  'id': id,
  'number': number,
  'label': '',
  'display_name': 'C$number',
  'state': state,
  'layout_row': null,
  'layout_col': null,
  'students': students,
  'seated_at': seatedAt,
  'seated_by_name_ar': seatedAt == null ? '' : 'د. سامر',
  'seated_by_name_en': seatedAt == null ? '' : 'Dr Samer',
  'status_reason': statusReason,
  'status_since': statusSince,
  'ticket_id': null,
  'fault_name_ar': faultNameAr,
  'fault_name_en': faultNameEn,
};

/// GET /clinics/4/chairs/now/: the morning session runs; C1 available, C2 busy (Layla and
/// Omar), C3 out of service, C4 reserved. The chairs come out of number order.
Map<String, Object?> clinicNowJson({
  bool closed = false,
  List<Map<String, Object?>>? chairs,
}) => <String, Object?>{
  'id': 4,
  'number': '2',
  'name_ar': 'عيادة اللبية',
  'name_en': 'Endodontics clinic',
  'layout_rows': 2,
  'layout_cols': 2,
  'closed': closed,
  'session_id': closed ? null : 1,
  'session_name_ar': closed ? '' : 'صباحية',
  'session_name_en': closed ? '' : 'Morning',
  'counts': <String, int>{},
  'chairs':
      chairs ??
      [
        chairNowJson(
          id: 13,
          number: 3,
          state: 'out_of_service',
          faultNameAr: 'تسرب ماء',
          faultNameEn: 'Water leak',
          statusSince: '2026-12-10T09:00:00Z',
        ),
        chairNowJson(),
        chairNowJson(
          id: 12,
          number: 2,
          state: 'busy',
          students: [
            boardStudentJson(),
            boardStudentJson(id: 8, nameAr: 'عمر نصر', nameEn: 'Omar Nasr'),
          ],
          seatedAt: seatedAtJson,
        ),
        chairNowJson(id: 14, number: 4, state: 'reserved'),
      ],
};

ClinicNow clinicNow({
  bool closed = false,
  List<Map<String, Object?>>? chairs,
}) => ClinicNow.fromJson(clinicNowJson(closed: closed, chairs: chairs));

/// C2 freed: every chair but C3 is available.
ClinicNow clinicNowFreed() => clinicNow(
  chairs: [
    chairNowJson(
      id: 13,
      number: 3,
      state: 'out_of_service',
      faultNameAr: 'تسرب ماء',
      faultNameEn: 'Water leak',
      statusSince: '2026-12-10T09:00:00Z',
    ),
    chairNowJson(),
    chairNowJson(id: 12, number: 2),
    chairNowJson(id: 14, number: 4, state: 'reserved'),
  ],
);

Map<String, Object?> seatableJson({
  int id = 20,
  String nameAr = 'رنا سليمان',
  String nameEn = 'Rana Suleiman',
  bool inClinicCourse = true,
  int? studentsPerChair = 3,
  int? chairId,
  int? plannedChairId,
}) => <String, Object?>{
  'id': id,
  'name_ar': nameAr,
  'name_en': nameEn,
  'university_id': '2021$id',
  'in_clinic_course': inClinicCourse,
  'students_per_chair': inClinicCourse ? studentsPerChair : null,
  'chair_id': chairId,
  'planned_chair_id': plannedChairId,
};

SeatableStudent seatable({
  int id = 20,
  String nameAr = 'رنا سليمان',
  String nameEn = 'Rana Suleiman',
  bool inClinicCourse = true,
  int? studentsPerChair = 3,
  int? chairId,
  int? plannedChairId,
}) => SeatableStudent.fromJson(
  seatableJson(
    id: id,
    nameAr: nameAr,
    nameEn: nameEn,
    inClinicCourse: inClinicCourse,
    studentsPerChair: studentsPerChair,
    chairId: chairId,
    plannedChairId: plannedChairId,
  ),
);

/// GET /clinics/4/seatable-students/: Rana planned for C4 first, then Sami, Hala and Nour,
/// and Layla, who sits at C2 now.
List<SeatableStudent> seatableStudentList() => [
  seatable(plannedChairId: 14),
  seatable(id: 21, nameAr: 'سامي علي', nameEn: 'Sami Ali'),
  seatable(id: 22, nameAr: 'هالة خوري', nameEn: 'Hala Khoury'),
  seatable(id: 23, nameAr: 'نور حمدان', nameEn: 'Nour Hamdan'),
  seatable(id: 7, nameAr: 'ليلى حداد', nameEn: 'Layla Haddad', chairId: 12),
];

Map<String, Object?> occupancyJson({
  int chairId = 11,
  List<int> studentIds = const [20],
  bool freed = false,
}) => <String, Object?>{
  'id': 300,
  'chair_id': chairId,
  'clinic_id': 4,
  'day': '2026-12-14',
  'session_id': 1,
  'student_ids': studentIds,
  'seated_by_id': 5,
  'seated_at': '2026-12-14T07:00:00Z',
  'ends_at': '2026-12-14T09:30:00Z',
  'freed_by_id': freed ? 5 : null,
  'freed_at': freed ? '2026-12-14T08:00:00Z' : null,
  'end_reason': freed ? 'freed' : null,
};

/// A [ChairsNowRepository] in memory. [error] is thrown by every call, or only by the call
/// named [failing]. [afterSeat] and [afterFree] become the chair table once the call is
/// answered (or refused), so a reload shows the change.
class FakeChairsNowRepository implements ChairsNowRepository {
  FakeChairsNowRepository({
    List<MyClinic>? clinics,
    ClinicNow? now,
    List<SeatableStudent>? students,
  }) : clinicList =
           clinics ??
           [
             clinic(id: 9, number: '10', name: 'عيادة التعويضات'),
             clinic(),
             clinic(id: 3, number: '1', name: 'المخبر', type: 'lab'),
           ],
       nowValue = now ?? clinicNow(),
       studentList = students ?? seatableStudentList();

  List<MyClinic> clinicList;
  ClinicNow nowValue;
  List<SeatableStudent> studentList;
  ClinicNow? afterSeat;
  ClinicNow? afterFree;
  Object? error;
  String? failing;
  Completer<void>? gate;
  final nowLoads = <int>[];
  final searches = <(int, String?)>[];
  final seats = <(int, List<int>)>[];
  final frees = <int>[];

  Future<T> _answer<T>(String call, T Function() value) async {
    if (error case final error? when failing == null || failing == call) {
      throw error;
    }
    return value();
  }

  @override
  Future<List<MyClinic>> clinics() => _answer('clinics', () => clinicList);

  @override
  Future<ClinicNow> chairsNow(int clinicId) {
    nowLoads.add(clinicId);
    return _answer('now', () => nowValue);
  }

  @override
  Future<List<SeatableStudent>> seatableStudents(
    int clinicId, {
    String? query,
  }) {
    searches.add((clinicId, query));
    return _answer('students', () {
      final q = query?.trim() ?? '';
      if (q.isEmpty) return studentList;
      return [
        for (final s in studentList)
          if (s.nameAr.contains(q) ||
              s.nameEn.toLowerCase().contains(q.toLowerCase()) ||
              (s.universityId ?? '').contains(q))
            s,
      ];
    });
  }

  @override
  Future<Occupancy> seat(int chairId, List<int> studentIds) async {
    seats.add((chairId, studentIds));
    await gate?.future;
    if (afterSeat case final next?) nowValue = next;
    return _answer(
      'seat',
      () => Occupancy.fromJson(
        occupancyJson(chairId: chairId, studentIds: studentIds),
      ),
    );
  }

  @override
  Future<Occupancy> free(int chairId) async {
    frees.add(chairId);
    await gate?.future;
    if (afterFree case final next?) nowValue = next;
    return _answer(
      'free',
      () => Occupancy.fromJson(
        occupancyJson(chairId: chairId, studentIds: [7, 8], freed: true),
      ),
    );
  }
}

/// The overrides of every test: the fake, the clock, and no automatic refresh unless
/// [refreshEvery] is given.
List<Override> chairsNowOverrides(
  FakeChairsNowRepository repository, {
  DateTime? now,
  Duration? refreshEvery,
}) => [
  chairsNowRepositoryProvider.overrideWithValue(repository),
  chairsNowClockProvider.overrideWithValue(() => now ?? testNow),
  chairsNowRefreshIntervalProvider.overrideWithValue(refreshEvery),
  chairsNowSearchDelayProvider.overrideWithValue(Duration.zero),
];

ProviderContainer chairsNowContainer(
  FakeChairsNowRepository repository, {
  Duration? refreshEvery,
}) => ProviderContainer(
  overrides: chairsNowOverrides(repository, refreshEvery: refreshEvery),
);
