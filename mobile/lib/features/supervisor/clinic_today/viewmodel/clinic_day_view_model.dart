import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../shared/models/scheduling.dart';
import '../model/clinic_grid.dart';
import 'clinic_today_providers.dart';

/// The family key of [clinicDayViewModelProvider]: a clinic and a date (no time).
typedef ClinicDayKey = ({int clinicId, DateTime day});

/// The grid of one clinic and day with the attendance marks not saved yet.
class ClinicDayState {
  const ClinicDayState({
    required this.grid,
    required this.tense,
    this.marks = const {},
    this.saving = false,
    this.moving,
  });

  final ClinicGrid grid;
  final DayTense tense;

  /// Unsaved marks by assignment ID (only those that differ from the server's value).
  final Map<int, bool> marks;

  /// The attendance request runs now.
  final bool saving;

  /// The assignment being moved now, if any.
  final int? moving;

  bool get canMark => tense.canMarkAttendance && !saving;

  bool get canMove => tense.canMove && moving == null;

  /// The attendance shown for [student]: the unsaved mark, else the saved one.
  bool? presentOf(DayStudent student) =>
      marks[student.assignmentId] ?? student.present;

  ClinicDayState copyWith({
    ClinicGrid? grid,
    Map<int, bool>? marks,
    bool? saving,
    int? Function()? moving,
  }) => ClinicDayState(
    grid: grid ?? this.grid,
    tense: tense,
    marks: marks ?? this.marks,
    saving: saving ?? this.saving,
    moving: moving != null ? moving() : this.moving,
  );
}

/// The chair × session grid of a clinic and day (SV-11, US-21): attendance is marked in a
/// draft and sent in one request; a student is moved to another chair for one session.
class ClinicDayViewModel extends AsyncNotifier<ClinicDayState> {
  ClinicDayViewModel(this.key);

  final ClinicDayKey key;

  @override
  Future<ClinicDayState> build() async {
    final previous = state.value;
    final now = ref.read(clinicTodayClockProvider)();
    final day = await ref
        .read(clinicTodayRepositoryProvider)
        .day(key.clinicId, key.day);
    final grid = ClinicGrid.of(day);
    // A reload keeps the unsaved marks of assignments still in the grid.
    final ids = grid.assignmentIds;
    final marks = {
      for (final MapEntry(:key, :value)
          in (previous?.marks ?? const <int, bool>{}).entries)
        if (ids.contains(key) && grid.student(key)?.present != value)
          key: value,
    };
    return ClinicDayState(
      grid: grid,
      tense: DayTense.of(key.day, now),
      marks: Map.unmodifiable(marks),
    );
  }

  /// Loads the grid again, keeping the unsaved marks.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }

  /// Marks assignment [assignmentId] present or absent in the draft.
  void mark(int assignmentId, bool present) => _edit((s) {
    final student = s.grid.student(assignmentId);
    if (student == null) return s;
    return s.copyWith(marks: _with(s.marks, student, present));
  });

  /// Marks every student of session [sessionId] present (or absent) in the draft.
  void markSession(int sessionId, {bool present = true}) => _edit((s) {
    var marks = s.marks;
    for (final student in s.grid.studentsIn(sessionId)) {
      marks = _with(marks, student, present);
    }
    return s.copyWith(marks: marks);
  });

  static Map<int, bool> _with(
    Map<int, bool> marks,
    DayStudent student,
    bool present,
  ) {
    final next = {...marks};
    if (student.present == present) {
      next.remove(student.assignmentId);
    } else {
      next[student.assignmentId] = present;
    }
    return Map.unmodifiable(next);
  }

  void _edit(ClinicDayState Function(ClinicDayState state) change) {
    final s = state.value;
    if (s == null || !s.canMark) return;
    state = AsyncData(change(s));
  }

  /// Sends every unsaved mark in one request. Null on success or when nothing is to send,
  /// otherwise the error to show (the marks are kept).
  Future<ApiError?> save() async {
    final s = state.value;
    if (s == null || s.saving || s.marks.isEmpty) return null;
    if (!s.tense.canMarkAttendance) {
      return const ApiError(code: 'attendance_in_future');
    }
    state = AsyncData(s.copyWith(saving: true));
    final ids = s.marks.keys.toList()..sort();
    try {
      final saved = await ref
          .read(clinicTodayRepositoryProvider)
          .markAttendance([
            for (final id in ids)
              AttendanceMark(assignmentId: id, present: s.marks[id]!),
          ]);
      final now = state.value ?? s;
      state = AsyncData(
        now.copyWith(
          grid: now.grid.withAttendance(saved),
          marks: const {},
          saving: false,
        ),
      );
      return null;
    } on ApiError catch (error) {
      final now = state.value ?? s;
      state = AsyncData(now.copyWith(saving: false));
      if (error.statusCode == 404) await refresh();
      return error;
    }
  }

  /// Moves assignment [assignmentId] to chair [chairId] for its session, then loads the
  /// grid again. A move the server would refuse is not sent.
  Future<ApiError?> move(int assignmentId, int chairId) async {
    final s = state.value;
    if (s == null || s.moving != null) return null;
    if (!s.tense.canMove) return const ApiError(code: 'day_in_past');
    final target = s.grid
        .moveTargets(assignmentId)
        .where((t) => t.chair.id == chairId)
        .firstOrNull;
    if (target == null) return const ApiError(code: 'chair_not_in_clinic');
    if (!target.enabled) return ApiError(code: target.block.code!);
    state = AsyncData(s.copyWith(moving: () => assignmentId));
    try {
      await ref.read(clinicTodayRepositoryProvider).move(assignmentId, chairId);
      await refresh();
      return null;
    } on ApiError catch (error) {
      final now = state.value ?? s;
      state = AsyncData(now.copyWith(moving: () => null));
      if (_reloadOn.contains(error.code) || error.statusCode == 404) {
        await refresh();
      }
      return error;
    } finally {
      final now = state.value;
      if (now != null && now.moving != null) {
        state = AsyncData(now.copyWith(moving: () => null));
      }
    }
  }

  /// The codes that mean the grid changed since it was loaded.
  static const _reloadOn = {
    'chair_taken',
    'chair_full',
    'chair_out_of_service',
  };
}

final clinicDayViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<ClinicDayViewModel, ClinicDayState, ClinicDayKey>(
      ClinicDayViewModel.new,
      retry: noClinicTodayRetry,
    );
