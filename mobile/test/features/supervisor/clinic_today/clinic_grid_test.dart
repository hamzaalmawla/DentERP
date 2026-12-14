import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/features/supervisor/clinic_today/model/clinic_grid.dart';
import 'package:spu_dental/shared/models/scheduling.dart';

import 'clinic_today_fixtures.dart';

void main() {
  test('sessions come by start time and chairs by number', () {
    final grid = ClinicGrid.of(clinicDay());

    expect(grid.sessions.map((s) => s.id), [1, 2]);
    expect(grid.chairs.map((c) => c.id), [11, 12, 13]);
    expect(grid.hasSetup, isTrue);
    expect(grid.isEmpty, isFalse);
  });

  test('cells are found by session and chair, with the students', () {
    final grid = ClinicGrid.of(clinicDay());

    expect(grid.cellsAt(1, 11).single.students.map((s) => s.assignmentId), [
      100,
      101,
    ]);
    expect(grid.cellsAt(2, 12), isEmpty);
    expect(grid.studentsIn(1).map((s) => s.assignmentId), [100, 101, 102, 103]);
    expect(grid.slotOf(102), (sessionId: 1, chairId: 12, courseId: 21));
    expect(grid.student(999), isNull);
    expect(grid.assignmentIds, {100, 101, 102, 103, 104});
  });

  test('an empty day has no students', () {
    final grid = ClinicGrid.of(clinicDay(cells: []));

    expect(grid.isEmpty, isTrue);
    expect(grid.hasSetup, isTrue);
    expect(ClinicGrid.of(clinicDay(chairs: [])).hasSetup, isFalse);
  });

  test('move targets block out-of-service, taken and full chairs', () {
    final grid = ClinicGrid.of(clinicDay());

    // Sami (103, course 20) on C3: C1 has two of two course-20 students, C2 is course 21's.
    final targets = grid.moveTargets(103);
    expect(targets.map((t) => (t.chair.id, t.block)), [
      (11, MoveBlock.full),
      (12, MoveBlock.taken),
    ]);
    expect(targets.last.takenBy?.code, 'DIA301');
    expect(targets.first.count, 2);
    expect(targets.first.capacity, 2);

    // Rana (102, course 21) on C2: C1 is taken by course 20, C3 is out of service.
    expect(grid.moveTargets(102).map((t) => (t.chair.id, t.block)), [
      (11, MoveBlock.taken),
      (13, MoveBlock.outOfService),
    ]);

    // In the afternoon C1 has one of two: C2 is free, C1 itself is not offered.
    final afternoon = grid.moveTargets(104);
    expect(afternoon.map((t) => (t.chair.id, t.enabled)), [
      (12, true),
      (13, false),
    ]);
    expect(grid.moveTargets(999), isEmpty);
    expect(MoveBlock.full.code, 'chair_full');
  });

  test('withAttendance applies the saved marks', () {
    final grid = ClinicGrid.of(clinicDay()).withAttendance([
      ChairAssignment.fromJson(assignmentJson(present: false)),
    ]);

    expect(grid.student(100)?.present, isFalse);
    expect(grid.student(101)?.present, isTrue);
  });

  test('day tense decides attendance and moves', () {
    final now = DateTime(2026, 12, 14, 23, 59);

    expect(DayTense.of(DateTime(2026, 12, 14), now), DayTense.today);
    expect(DayTense.of(DateTime(2026, 12, 13), now), DayTense.past);
    expect(DayTense.of(DateTime(2026, 12, 15), now), DayTense.future);
    expect(DayTense.past.canMarkAttendance, isTrue);
    expect(DayTense.past.canMove, isFalse);
    expect(DayTense.future.canMarkAttendance, isFalse);
    expect(DayTense.future.canMove, isTrue);
    expect(isoDate(DateTime(2026, 3, 5)), '2026-03-05');
  });

  test('grid clinics leave labs out and come by number', () {
    final clinics = gridClinics([
      clinic(id: 9, number: '10'),
      clinic(id: 3, number: '1', type: 'lab'),
      clinic(id: 5, number: '3', type: 'diagnosis'),
      clinic(),
    ]);

    expect(clinics.map((c) => c.id), [4, 5, 9]);
  });

  test('names fall back to the other language', () {
    expect(pickName('en', 'ليلى', 'Layla'), 'Layla');
    expect(pickName('ar', 'ليلى', 'Layla'), 'ليلى');
    expect(pickName('en', 'ليلى', ' '), 'ليلى');
    expect(shortTime('08:30:00'), '08:30');
  });
}
