import 'dart:math' show min;

import 'package:intl/intl.dart';

import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/scheduling.dart';

/// The fewest and the most students seated at one chair (BR-15).
const minSeatStudents = 1;
const maxSeatStudents = 3;

/// True when [studentIds] can be seated at one chair: one to three different students
/// (the API refuses anything else with `students_count`).
bool seatCountValid(List<int> studentIds) =>
    studentIds.length >= minSeatStudents &&
    studentIds.length <= maxSeatStudents &&
    studentIds.toSet().length == studentIds.length;

/// The number of students the courses of [students] allow at one chair, when more are chosen;
/// null when there is nothing to warn about. A student without a course in the clinic has no
/// number.
int? chairLimitPassed(List<SeatableStudent> students) {
  final limits = [for (final s in students) ?s.studentsPerChair];
  if (limits.isEmpty) return null;
  final limit = limits.reduce(min);
  return students.length > limit ? limit : null;
}

/// The state a chair is shown in, as on the dean's live board (design section 11): out of
/// service wins over the others; every other chair is closed while no session runs.
enum ChairShown { outOfService, busy, reserved, available, closed }

/// Why a chair cannot be given now, or [none]. Each blocked reason is the API's refusal
/// for the same seat.
enum SeatBlock {
  none(null),
  noSessionNow('no_session_now'),
  outOfService('chair_out_of_service'),
  busy('chair_busy'),
  notInClinic('chair_not_in_clinic');

  const SeatBlock(this.code);

  /// The API's error code for this refusal.
  final String? code;
}

/// The chair table of one clinic now (SV-15, US-26), read from `GET
/// clinics/{id}/chairs/now/`.
class ChairBoard {
  ChairBoard(this.clinic)
    : chairs = List.unmodifiable(
        <ChairNow>[...clinic.chairs]..sort((a, b) {
          final byNumber = a.number.compareTo(b.number);
          return byNumber != 0 ? byNumber : a.id.compareTo(b.id);
        }),
      );

  final ClinicNow clinic;

  /// The clinic's active chairs, by number.
  final List<ChairNow> chairs;

  /// No session is running in the clinic now.
  bool get closed => clinic.closed;

  ChairNow? chair(int id) => chairs.where((c) => c.id == id).firstOrNull;

  /// The state [chair] is shown in.
  ChairShown shownOf(ChairNow chair) => switch (chair.state) {
    ChairState.outOfService => ChairShown.outOfService,
    _ when closed => ChairShown.closed,
    ChairState.busy => ChairShown.busy,
    ChairState.reserved => ChairShown.reserved,
    ChairState.available => ChairShown.available,
    // A state this app does not know yet: never offered for seating.
    ChairState.unknown => ChairShown.busy,
  };

  /// How many chairs are shown in each state (only the states present).
  Map<ChairShown, int> get counts {
    final counts = <ChairShown, int>{};
    for (final chair in chairs) {
      counts.update(shownOf(chair), (n) => n + 1, ifAbsent: () => 1);
    }
    return Map.unmodifiable(counts);
  }

  /// Why chair [chairId] cannot be given now, or [SeatBlock.none]. A reserved chair is
  /// free: it is planned for this session and nobody sits there yet.
  SeatBlock seatBlock(int chairId) {
    final chair = this.chair(chairId);
    if (chair == null) return SeatBlock.notInClinic;
    if (chair.state == ChairState.outOfService) return SeatBlock.outOfService;
    if (closed) return SeatBlock.noSessionNow;
    return switch (chair.state) {
      ChairState.available || ChairState.reserved => SeatBlock.none,
      _ => SeatBlock.busy,
    };
  }

  /// The chairs that can be given now.
  List<ChairNow> get freeChairs => [
    for (final chair in chairs)
      if (seatBlock(chair.id) == SeatBlock.none) chair,
  ];
}

/// Clinics a supervisor may seat students in: the diagnosis and treatment clinics (labs
/// have no chairs in release 1), numbers in numeric order when both are numbers.
List<MyClinic> seatClinics(Iterable<MyClinic> clinics) =>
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

/// The name in the app language, falling back to the other language when one is empty.
String pickName(String languageCode, String ar, String en) {
  final first = (languageCode == 'en' ? en : ar).trim();
  final other = (languageCode == 'en' ? ar : en).trim();
  return first.isNotEmpty ? first : other;
}

/// [value] as a local clock time (`08:40`) in [locale].
String clockTime(String locale, DateTime value) =>
    DateFormat.Hm(locale).format(value.toLocal());

/// [value] as a local date (`10 Dec`) in [locale].
String shortDate(String locale, DateTime value) =>
    DateFormat.MMMd(locale).format(value.toLocal());
