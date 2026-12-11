import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/features/profile/viewmodel/profile_providers.dart';
import 'package:spu_dental/features/student/schedule/model/schedule_repository.dart';
import 'package:spu_dental/features/student/schedule/viewmodel/schedule_providers.dart';
import 'package:spu_dental/shared/models/auth.dart';
import 'package:spu_dental/shared/models/scheduling.dart';

/// The logged-in student in these tests.
const myId = 7;

/// Another student, whose rows must never be shown.
const otherId = 99;

/// "Today" in these tests: Saturday 12 December 2026, 08:30.
final now = DateTime(2026, 12, 12, 8, 30);

/// One `ScheduleEntry` of GET /schedule/ as the API sends it.
Map<String, Object?> entryJson({
  int assignmentId = 1,
  String day = '2026-12-12',
  int sessionId = 1,
  String sessionNameAr = 'الجلسة الأولى',
  String sessionNameEn = 'First session',
  String? startTime = '08:00:00',
  String? endTime = '10:00:00',
  String chair = '3',
  int studentId = myId,
  bool? present,
}) => <String, Object?>{
  'assignment_id': assignmentId,
  'day': day,
  'session_id': sessionId,
  'session_name_ar': sessionNameAr,
  'session_name_en': sessionNameEn,
  'start_time': startTime,
  'end_time': endTime,
  'clinic_id': 4,
  'clinic_number': '2',
  'clinic_name_ar': 'عيادة اللبية',
  'clinic_name_en': 'Endodontics clinic',
  'chair_id': 30 + assignmentId,
  'chair_display_name': chair,
  'course_id': 5,
  'course_code': 'ENDO-401',
  'course_name_ar': 'مداواة لبية ١',
  'course_name_en': 'Endodontics 1',
  'student_id': studentId,
  'present': present,
};

ScheduleEntry entry({
  int assignmentId = 1,
  String day = '2026-12-12',
  int sessionId = 1,
  String sessionNameAr = 'الجلسة الأولى',
  String sessionNameEn = 'First session',
  String? startTime = '08:00:00',
  String? endTime = '10:00:00',
  String chair = '3',
  int studentId = myId,
  bool? present,
}) => ScheduleEntry.fromJson(
  entryJson(
    assignmentId: assignmentId,
    day: day,
    sessionId: sessionId,
    sessionNameAr: sessionNameAr,
    sessionNameEn: sessionNameEn,
    startTime: startTime,
    endTime: endTime,
    chair: chair,
    studentId: studentId,
    present: present,
  ),
);

/// The `GET me/` profile of the logged-in student.
Profile me({int id = myId}) => Profile.fromJson(<String, Object?>{
  'id': id,
  'username': 'lina.k',
  'full_name_ar': 'لينا خوري',
  'full_name_en': 'Lina Khoury',
  'phone': '',
  'university_id': '20231234',
  'roles': ['student'],
  'active_role': null,
  'must_change_password': false,
  'last_login': null,
});

/// A [ScheduleRepository] that answers with [entries], or throws [error].
class FakeScheduleRepository implements ScheduleRepository {
  FakeScheduleRepository([this.entries = const <ScheduleEntry>[]]);

  List<ScheduleEntry> entries;
  Object? error;
  int calls = 0;

  @override
  Future<List<ScheduleEntry>> load({DateTime? from}) async {
    calls++;
    if (error case final error?) throw error;
    return entries;
  }
}

/// The overrides every schedule test needs: the fake repository, the logged-in student
/// and a fixed clock.
List<Override> scheduleOverrides(FakeScheduleRepository repository, {Profile? profile}) => [
  scheduleRepositoryProvider.overrideWithValue(repository),
  myProfileProvider.overrideWith((ref) async => profile ?? me()),
  scheduleClockProvider.overrideWithValue(() => now),
];

ProviderContainer scheduleContainer(FakeScheduleRepository repository, {Profile? profile}) =>
    ProviderContainer(overrides: scheduleOverrides(repository, profile: profile));
