import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../shared/models/scheduling.dart';
import '../model/chair_board.dart';
import 'chair_board_view_model.dart';
import 'chairs_now_providers.dart';

/// What happened when a student was tapped in the list.
enum SeatToggle {
  added,
  removed,

  /// Three students are chosen already.
  full,

  /// The student sits at a chair now and cannot be seated again.
  seated,
}

/// The students offered for seating, the search and the students chosen (in the order
/// chosen).
class SeatStudentsState {
  const SeatStudentsState({
    required this.results,
    this.query = '',
    this.selected = const [],
    this.searching = false,
    this.searchFailed = false,
  });

  final List<SeatableStudent> results;
  final String query;
  final List<SeatableStudent> selected;
  final bool searching;
  final bool searchFailed;

  List<int> get selectedIds => [for (final s in selected) s.id];

  bool isSelected(int studentId) => selected.any((s) => s.id == studentId);

  /// The chosen students of no course in this clinic: they can be seated, with a warning.
  List<SeatableStudent> get notEnrolled => [
    for (final s in selected)
      if (!s.inClinicCourse) s,
  ];

  /// How many students their course allows at one chair, when more are chosen; null otherwise.
  int? get limitPassed => chairLimitPassed(selected);

  /// One to three students are chosen.
  bool get canContinue => seatCountValid(selectedIds);

  SeatStudentsState copyWith({
    List<SeatableStudent>? results,
    String? query,
    List<SeatableStudent>? selected,
    bool? searching,
    bool? searchFailed,
  }) => SeatStudentsState(
    results: results ?? this.results,
    query: query ?? this.query,
    selected: selected ?? this.selected,
    searching: searching ?? this.searching,
    searchFailed: searchFailed ?? this.searchFailed,
  );
}

/// Choosing the one to three students to seat in a clinic (SV-15, US-26): the students
/// planned for the session first, a search by name or university ID, and the seat itself.
class SeatStudentsViewModel extends AsyncNotifier<SeatStudentsState> {
  SeatStudentsViewModel(this.clinicId);

  final int clinicId;

  Timer? _debounce;
  Completer<void>? _pending;
  int _generation = 0;

  @override
  Future<SeatStudentsState> build() async {
    ref.onDispose(() {
      _debounce?.cancel();
      _finishPending();
    });
    final results = await ref
        .read(chairsNowRepositoryProvider)
        .seatableStudents(clinicId);
    return SeatStudentsState(results: List.unmodifiable(results));
  }

  /// Loads the list again (retry), or runs the current search again, keeping the chosen
  /// students that are still free to seat.
  Future<void> reload() async {
    final s = state.value;
    if (s == null) {
      ref.invalidateSelf();
      try {
        await future;
      } on Object {
        // The failure is shown from the state.
      }
      return;
    }
    await _load(s.query);
  }

  /// Searches [query] once typing pauses; the returned future ends when that search is
  /// answered (or replaced by a later one).
  Future<void> search(String query) {
    final s = state.value;
    if (s == null) return Future.value();
    state = AsyncData(s.copyWith(query: query));
    _debounce?.cancel();
    final pending = _pending ??= Completer<void>();
    _debounce = Timer(ref.read(chairsNowSearchDelayProvider), () async {
      await _load(query);
      _finishPending();
    });
    return pending.future;
  }

  void _finishPending() {
    final pending = _pending;
    _pending = null;
    if (pending != null && !pending.isCompleted) pending.complete();
  }

  Future<void> _load(String query) async {
    final generation = ++_generation;
    final before = state.value;
    if (before == null) return;
    state = AsyncData(before.copyWith(searching: true));
    try {
      final results = await ref
          .read(chairsNowRepositoryProvider)
          .seatableStudents(clinicId, query: query);
      final now = state.value;
      if (now == null || generation != _generation) return;
      // A chosen student found seated elsewhere is dropped.
      final seatedNow = {
        for (final r in results)
          if (r.chairId != null) r.id,
      };
      state = AsyncData(
        now.copyWith(
          results: List.unmodifiable(results),
          selected: List.unmodifiable([
            for (final s in now.selected)
              if (!seatedNow.contains(s.id)) s,
          ]),
          searching: false,
          searchFailed: false,
        ),
      );
    } on Object {
      final now = state.value;
      if (now == null || generation != _generation) return;
      state = AsyncData(now.copyWith(searching: false, searchFailed: true));
    }
  }

  /// Chooses [student], or drops them when chosen already.
  SeatToggle toggle(SeatableStudent student) {
    final s = state.value;
    if (s == null) return SeatToggle.full;
    if (s.isSelected(student.id)) {
      state = AsyncData(
        s.copyWith(
          selected: List.unmodifiable([
            for (final c in s.selected)
              if (c.id != student.id) c,
          ]),
        ),
      );
      return SeatToggle.removed;
    }
    if (student.chairId != null) return SeatToggle.seated;
    if (s.selected.length >= maxSeatStudents) return SeatToggle.full;
    state = AsyncData(
      s.copyWith(selected: List.unmodifiable([...s.selected, student])),
    );
    return SeatToggle.added;
  }

  /// Seats the chosen students at chair [chairId] through the chair table. Null on
  /// success, otherwise the error to show; `student_already_seated` loads the list again.
  Future<ApiError?> seatAt(int chairId) async {
    final s = state.value;
    if (s == null) return null;
    final error = await ref
        .read(chairBoardViewModelProvider(clinicId).notifier)
        .seat(chairId, s.selectedIds);
    if (error?.code == 'student_already_seated') await reload();
    return error;
  }

  /// The shown name of chair [chairId] of the clinic's table, if it is loaded.
  String? chairName(int chairId) => ref
      .read(chairBoardViewModelProvider(clinicId))
      .value
      ?.board
      .chair(chairId)
      ?.displayName;
}

final seatStudentsViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<SeatStudentsViewModel, SeatStudentsState, int>(
      SeatStudentsViewModel.new,
      retry: noChairsNowRetry,
    );
