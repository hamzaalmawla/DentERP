import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/features/supervisor/clinic_today/model/clinic_today_repository.dart';
import 'package:spu_dental/features/supervisor/clinic_today/viewmodel/clinic_today_providers.dart';
import 'package:spu_dental/shared/models/clinics.dart';
import 'package:spu_dental/shared/models/scheduling.dart';

/// The phone's "now" in every test: Monday 14 December 2026, 10:00.
final testNow = DateTime(2026, 12, 14, 10);

/// The test day (today).
final testDay = DateTime(2026, 12, 14);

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

Map<String, Object?> studentJson({
  int assignmentId = 100,
  int studentId = 7,
  String nameAr = 'ليلى حداد',
  String nameEn = 'Layla Haddad',
  bool? present,
}) => <String, Object?>{
  'assignment_id': assignmentId,
  'student_id': studentId,
  'name_ar': nameAr,
  'name_en': nameEn,
  'university_id': '2021$studentId',
  'present': present,
};

Map<String, Object?> cellJson({
  int sessionId = 1,
  int chairId = 11,
  int courseId = 20,
  List<Map<String, Object?>>? students,
}) => <String, Object?>{
  'session_id': sessionId,
  'chair_id': chairId,
  'course_id': courseId,
  'students': students ?? [studentJson()],
};

Map<String, Object?> chairJson({
  int id = 11,
  int number = 1,
  bool inService = true,
}) => <String, Object?>{
  'id': id,
  'number': number,
  'display_name': 'C$number',
  'in_service': inService,
};

/// GET /clinics/4/today/: two sessions (afternoon listed first), three chairs (chair 13 out
/// of service, listed first), courses 20 (two students per chair) and 21 (one). In the
/// morning Layla (100) and Omar (101) are on C1 for course 20, Rana (102) on C2 for course
/// 21, and Sami (103) on the out-of-service C3 for course 20; in the afternoon Layla (104)
/// is on C1.
Map<String, Object?> dayJson({
  String date = '2026-12-14',
  List<Map<String, Object?>>? cells,
  List<Map<String, Object?>>? chairs,
  List<Map<String, Object?>>? sessions,
}) => <String, Object?>{
  'clinic_id': 4,
  'clinic_number': '2',
  'clinic_name_ar': 'عيادة اللبية',
  'clinic_name_en': 'Endodontics clinic',
  'day': date,
  'sessions':
      sessions ??
      [
        {
          'id': 2,
          'name_ar': 'مسائية',
          'name_en': 'Afternoon',
          'start_time': '13:00:00',
          'end_time': '16:00:00',
        },
        {
          'id': 1,
          'name_ar': 'صباحية',
          'name_en': 'Morning',
          'start_time': '08:30:00',
          'end_time': '12:30:00',
        },
      ],
  'chairs':
      chairs ??
      [
        chairJson(id: 13, number: 3, inService: false),
        chairJson(),
        chairJson(id: 12, number: 2),
      ],
  'courses': [
    {
      'id': 20,
      'code': 'END401',
      'name_ar': 'مداواة لبية',
      'name_en': 'Endodontics',
      'students_per_chair': 2,
    },
    {
      'id': 21,
      'code': 'DIA301',
      'name_ar': 'تشخيص',
      'name_en': 'Diagnosis',
      'students_per_chair': 1,
    },
  ],
  'cells':
      cells ??
      [
        cellJson(
          students: [
            studentJson(),
            studentJson(
              assignmentId: 101,
              studentId: 8,
              nameAr: 'عمر نصر',
              nameEn: 'Omar Nasr',
              present: true,
            ),
          ],
        ),
        cellJson(
          chairId: 12,
          courseId: 21,
          students: [
            studentJson(
              assignmentId: 102,
              studentId: 9,
              nameAr: 'رنا سليمان',
              nameEn: 'Rana Suleiman',
            ),
          ],
        ),
        cellJson(
          chairId: 13,
          students: [
            studentJson(
              assignmentId: 103,
              studentId: 10,
              nameAr: 'سامي علي',
              nameEn: 'Sami Ali',
            ),
          ],
        ),
        cellJson(sessionId: 2, students: [studentJson(assignmentId: 104)]),
      ],
};

ClinicDay clinicDay({
  String date = '2026-12-14',
  List<Map<String, Object?>>? cells,
  List<Map<String, Object?>>? chairs,
  List<Map<String, Object?>>? sessions,
}) => ClinicDay.fromJson(
  dayJson(date: date, cells: cells, chairs: chairs, sessions: sessions),
);

Map<String, Object?> assignmentJson({
  int id = 100,
  int chairId = 11,
  bool? present = true,
  String day = '2026-12-14',
}) => <String, Object?>{
  'id': id,
  'day': day,
  'session_id': 1,
  'clinic_id': 4,
  'chair_id': chairId,
  'course_id': 20,
  'student_id': 7,
  'present': present,
};

/// A [ClinicTodayRepository] in memory. [error] is thrown by every call, or only by the
/// call named [failing]. A move is applied to [dayValue], so a reload shows it.
class FakeClinicTodayRepository implements ClinicTodayRepository {
  FakeClinicTodayRepository({List<ClinicWithChairs>? clinics, ClinicDay? day})
    : clinicList =
          clinics ??
          [
            clinic(id: 9, number: '10', name: 'عيادة التعويضات'),
            clinic(),
            clinic(id: 3, number: '1', name: 'المخبر', type: 'lab'),
          ],
      dayValue = day ?? clinicDay();

  List<ClinicWithChairs> clinicList;
  ClinicDay dayValue;
  Object? error;
  String? failing;
  Completer<void>? gate;
  final dayLoads = <(int, DateTime)>[];
  final attendanceRequests = <List<AttendanceMark>>[];
  final moves = <(int, int)>[];

  Future<T> _answer<T>(String call, T Function() value) async {
    if (error case final error? when failing == null || failing == call) {
      throw error;
    }
    return value();
  }

  @override
  Future<List<ClinicWithChairs>> clinics() =>
      _answer('clinics', () => clinicList);

  @override
  Future<ClinicDay> day(int clinicId, DateTime day) {
    dayLoads.add((clinicId, day));
    return _answer('day', () => dayValue);
  }

  @override
  Future<List<ChairAssignment>> markAttendance(
    List<AttendanceMark> marks,
  ) async {
    attendanceRequests.add(marks);
    await gate?.future;
    return _answer(
      'attendance',
      () => [
        for (final mark in marks)
          ChairAssignment.fromJson(
            assignmentJson(id: mark.assignmentId, present: mark.present),
          ),
      ],
    );
  }

  @override
  Future<ChairAssignment> move(int assignmentId, int chairId) async {
    moves.add((assignmentId, chairId));
    await gate?.future;
    return _answer('move', () {
      dayValue = _moved(dayValue, assignmentId, chairId);
      return ChairAssignment.fromJson(
        assignmentJson(id: assignmentId, chairId: chairId, present: null),
      );
    });
  }

  static ClinicDay _moved(ClinicDay day, int assignmentId, int chairId) {
    DayStudent? moved;
    DayCell? from;
    final cells = <DayCell>[];
    for (final cell in day.cells) {
      final keep = [
        for (final s in cell.students)
          if (s.assignmentId != assignmentId) s,
      ];
      if (keep.length != cell.students.length) {
        moved = cell.students.firstWhere((s) => s.assignmentId == assignmentId);
        from = cell;
      }
      cells.add(cell.copyWith(students: keep));
    }
    if (moved == null || from == null) return day;
    final index = cells.indexWhere(
      (c) =>
          c.sessionId == from!.sessionId &&
          c.chairId == chairId &&
          c.courseId == from.courseId,
    );
    if (index >= 0) {
      cells[index] = cells[index].copyWith(
        students: [...cells[index].students, moved],
      );
    } else {
      cells.add(from.copyWith(chairId: chairId, students: [moved]));
    }
    return day.copyWith(
      cells: [
        for (final c in cells)
          if (c.students.isNotEmpty) c,
      ],
    );
  }
}

List<Override> clinicTodayOverrides(
  FakeClinicTodayRepository repository, {
  DateTime? now,
}) => [
  clinicTodayRepositoryProvider.overrideWithValue(repository),
  clinicTodayClockProvider.overrideWithValue(() => now ?? testNow),
];

ProviderContainer clinicTodayContainer(
  FakeClinicTodayRepository repository, {
  DateTime? now,
}) => ProviderContainer(overrides: clinicTodayOverrides(repository, now: now));
