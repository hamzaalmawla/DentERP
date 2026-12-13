import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/json_config.dart';
import '../../../../shared/models/scheduling.dart';

/// The calendar date of [value] (midnight, local), so two dates compare by day.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// [day] as the API writes a date (`2026-12-14`).
String isoDate(DateTime day) => const DateOnlyConverter().toJson(day);

/// Where a day stands against today: attendance is marked on the day of the session or after
/// it (`attendance_in_future`), and a student is moved on that day or before it
/// (`day_in_past`).
enum DayTense {
  past,
  today,
  future;

  /// The tense of [day] when the phone's clock says [now].
  static DayTense of(DateTime day, DateTime now) {
    final a = dateOnly(day);
    final b = dateOnly(now);
    return a.isBefore(b)
        ? past
        : a.isAfter(b)
        ? future
        : today;
  }

  bool get canMarkAttendance => this != future;

  bool get canMove => this != past;
}

/// Where one assignment sits in the grid.
typedef Slot = ({int sessionId, int chairId, int courseId});

/// Why a chair cannot take a moved student, or [none]. Each blocked reason is the API's
/// refusal for the same move.
enum MoveBlock {
  none(null),
  outOfService('chair_out_of_service'),
  taken('chair_taken'),
  full('chair_full');

  const MoveBlock(this.code);

  /// The API's error code for this refusal.
  final String? code;
}

/// A chair offered when moving a student: its course's students already there and why it
/// cannot be picked, if so.
class MoveTarget {
  const MoveTarget({
    required this.chair,
    required this.block,
    required this.count,
    required this.capacity,
    this.takenBy,
  });

  final PlanChair chair;
  final MoveBlock block;

  /// Students of the moved student's course on this chair in the session.
  final int count;

  /// The course's students per chair.
  final int capacity;

  /// The course that holds the chair in the session, when [block] is [MoveBlock.taken].
  final PlanCourse? takenBy;

  bool get enabled => block == MoveBlock.none;
}

/// The chair × session grid of one clinic and day (SV-11, US-21), read from
/// `GET /clinics/{id}/today/`: sessions by start time, chairs by number, and the cells of
/// each (session, chair). Chairs out of service keep their cells, so the supervisor sees
/// whom to move (BR-12).
class ClinicGrid {
  ClinicGrid._(this.day, this.sessions, this.chairs, this._courses, this._cells);

  factory ClinicGrid.of(ClinicDay day) {
    final sessions = [...day.sessions]
      ..sort((a, b) {
        final byStart = a.startTime.compareTo(b.startTime);
        return byStart != 0 ? byStart : a.id.compareTo(b.id);
      });
    final chairs = [...day.chairs]
      ..sort((a, b) {
        final byNumber = a.number.compareTo(b.number);
        return byNumber != 0 ? byNumber : a.id.compareTo(b.id);
      });
    final cells = <(int, int), List<DayCell>>{};
    for (final cell in day.cells) {
      cells.putIfAbsent((cell.sessionId, cell.chairId), () => []).add(cell);
    }
    for (final list in cells.values) {
      list.sort((a, b) => a.courseId.compareTo(b.courseId));
    }
    return ClinicGrid._(
      day,
      List.unmodifiable(sessions),
      List.unmodifiable(chairs),
      {for (final course in day.courses) course.id: course},
      cells,
    );
  }

  /// The server's answer the grid was built from.
  final ClinicDay day;

  /// The sessions, earliest first.
  final List<PlanSession> sessions;

  /// The chairs of the clinic, by number.
  final List<PlanChair> chairs;

  final Map<int, PlanCourse> _courses;
  final Map<(int, int), List<DayCell>> _cells;

  /// The clinic has chairs and sessions to draw.
  bool get hasSetup => sessions.isNotEmpty && chairs.isNotEmpty;

  /// No student is distributed on this day.
  bool get isEmpty => day.cells.every((c) => c.students.isEmpty);

  PlanCourse? course(int id) => _courses[id];

  PlanChair? chair(int id) => chairs.where((c) => c.id == id).firstOrNull;

  PlanSession? session(int id) => sessions.where((s) => s.id == id).firstOrNull;

  /// The cells of chair [chairId] in session [sessionId], one per course.
  List<DayCell> cellsAt(int sessionId, int chairId) =>
      _cells[(sessionId, chairId)] ?? const [];

  /// Every student of session [sessionId], chair by chair.
  List<DayStudent> studentsIn(int sessionId) => [
    for (final chair in chairs)
      for (final cell in cellsAt(sessionId, chair.id)) ...cell.students,
  ];

  /// Every assignment ID in the grid.
  Set<int> get assignmentIds => {
    for (final cell in day.cells)
      for (final student in cell.students) student.assignmentId,
  };

  /// The student of assignment [assignmentId], or null when it is not in the grid.
  DayStudent? student(int assignmentId) => _find(assignmentId)?.$2;

  /// Where assignment [assignmentId] sits, or null when it is not in the grid.
  Slot? slotOf(int assignmentId) => _find(assignmentId)?.$1;

  (Slot, DayStudent)? _find(int assignmentId) {
    for (final cell in day.cells) {
      for (final student in cell.students) {
        if (student.assignmentId == assignmentId) {
          return (
            (
              sessionId: cell.sessionId,
              chairId: cell.chairId,
              courseId: cell.courseId,
            ),
            student,
          );
        }
      }
    }
    return null;
  }

  /// The other chairs of the clinic for moving assignment [assignmentId] in its session,
  /// by number: out of service, held by another course and full chairs are blocked, as the
  /// server would refuse them.
  List<MoveTarget> moveTargets(int assignmentId) {
    final slot = slotOf(assignmentId);
    if (slot == null) return const [];
    final capacity = _courses[slot.courseId]?.studentsPerChair ?? 1;
    return [
      for (final chair in chairs)
        if (chair.id != slot.chairId)
          _target(chair, slot, capacity),
    ];
  }

  MoveTarget _target(PlanChair chair, Slot slot, int capacity) {
    final cells = cellsAt(slot.sessionId, chair.id);
    final other = cells
        .where((c) => c.courseId != slot.courseId && c.students.isNotEmpty)
        .firstOrNull;
    final count = cells
        .where((c) => c.courseId == slot.courseId)
        .fold<int>(0, (sum, c) => sum + c.students.length);
    final block = !chair.inService
        ? MoveBlock.outOfService
        : other != null
        ? MoveBlock.taken
        : count >= capacity
        ? MoveBlock.full
        : MoveBlock.none;
    return MoveTarget(
      chair: chair,
      block: block,
      count: count,
      capacity: capacity,
      takenBy: other == null ? null : _courses[other.courseId],
    );
  }

  /// The grid with the attendance of [saved] (the answer of `POST /attendance/`).
  ClinicGrid withAttendance(Iterable<ChairAssignment> saved) {
    final present = {for (final a in saved) a.id: a.present};
    if (present.isEmpty) return this;
    return ClinicGrid.of(
      day.copyWith(
        cells: [
          for (final cell in day.cells)
            cell.copyWith(
              students: [
                for (final student in cell.students)
                  present.containsKey(student.assignmentId)
                      ? student.copyWith(
                          present: present[student.assignmentId],
                        )
                      : student,
              ],
            ),
        ],
      ),
    );
  }
}

/// Clinics a supervisor may open here: the diagnosis and treatment clinics (labs have no
/// chair distribution in release 1), numbers in numeric order when both are numbers.
List<ClinicWithChairs> gridClinics(Iterable<ClinicWithChairs> clinics) =>
    [
      for (final clinic in clinics)
        if (clinic.type == ClinicType.diagnosis ||
            clinic.type == ClinicType.treatment)
          clinic,
    ]..sort((a, b) {
      final x = int.tryParse(a.number);
      final y = int.tryParse(b.number);
      final byNumber = (x != null && y != null)
          ? x.compareTo(y)
          : a.number.compareTo(b.number);
      return byNumber != 0 ? byNumber : a.id.compareTo(b.id);
    });

/// The names in the app language, falling back to the other language when one is empty.
String pickName(String languageCode, String ar, String en) {
  final first = (languageCode == 'en' ? en : ar).trim();
  final other = (languageCode == 'en' ? ar : en).trim();
  return first.isNotEmpty ? first : other;
}

/// `08:00:00` as `08:00`.
String shortTime(String time) {
  final parts = time.split(':');
  return parts.length >= 2 ? '${parts[0]}:${parts[1]}' : time;
}
