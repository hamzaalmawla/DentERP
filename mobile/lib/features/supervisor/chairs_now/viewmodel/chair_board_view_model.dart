import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../shared/models/enums.dart';
import '../model/chair_board.dart';
import 'chairs_now_providers.dart';

/// The chair table of one clinic, when it was loaded, and the seat or free running now.
class ChairBoardState {
  const ChairBoardState({
    required this.board,
    required this.updatedAt,
    this.refreshFailed = false,
    this.working,
  });

  final ChairBoard board;

  /// When [board] was loaded (the phone's clock).
  final DateTime updatedAt;

  /// The last refresh failed; [board] is the one loaded at [updatedAt].
  final bool refreshFailed;

  /// The chair being given or freed now, if any.
  final int? working;

  bool get canSeat => working == null && board.freeChairs.isNotEmpty;

  ChairBoardState copyWith({
    ChairBoard? board,
    DateTime? updatedAt,
    bool? refreshFailed,
    int? Function()? working,
  }) => ChairBoardState(
    board: board ?? this.board,
    updatedAt: updatedAt ?? this.updatedAt,
    refreshFailed: refreshFailed ?? this.refreshFailed,
    working: working != null ? working() : this.working,
  );
}

/// The chair table of a clinic now (SV-15, US-26), loaded again every 15 seconds while it
/// is open. The supervisor gives a free chair to one to three students and frees a busy
/// chair; each calls the API once, then loads the table again.
class ChairBoardViewModel extends AsyncNotifier<ChairBoardState> {
  ChairBoardViewModel(this.clinicId);

  final int clinicId;

  bool _refreshing = false;

  @override
  Future<ChairBoardState> build() async {
    final every = ref.read(chairsNowRefreshIntervalProvider);
    if (every != null) {
      final timer = Timer.periodic(every, (_) => refresh().ignore());
      ref.onDispose(timer.cancel);
    }
    final now = await ref.read(chairsNowRepositoryProvider).chairsNow(clinicId);
    return ChairBoardState(
      board: ChairBoard(now),
      updatedAt: ref.read(chairsNowClockProvider)(),
    );
  }

  /// Loads the table again. While a table is shown, a failure keeps it and sets
  /// [ChairBoardState.refreshFailed]; before that, the failure is the state (retry).
  Future<void> refresh() async {
    if (state.value == null) {
      ref.invalidateSelf();
      try {
        await future;
      } on Object {
        // The failure is shown from the state.
      }
      return;
    }
    if (_refreshing) return;
    _refreshing = true;
    try {
      final now = await ref
          .read(chairsNowRepositoryProvider)
          .chairsNow(clinicId);
      final current = state.value;
      if (current == null) return;
      state = AsyncData(
        current.copyWith(
          board: ChairBoard(now),
          updatedAt: ref.read(chairsNowClockProvider)(),
          refreshFailed: false,
        ),
      );
    } on Object {
      final current = state.value;
      if (current != null) {
        state = AsyncData(current.copyWith(refreshFailed: true));
      }
    } finally {
      _refreshing = false;
    }
  }

  /// Gives chair [chairId] to [studentIds], then loads the table again. Null on success,
  /// otherwise the error to show. A seat the server would refuse is not sent.
  Future<ApiError?> seat(int chairId, List<int> studentIds) async {
    final s = state.value;
    if (s == null || s.working != null) return null;
    if (!seatCountValid(studentIds)) {
      return const ApiError(code: 'students_count');
    }
    final block = s.board.seatBlock(chairId);
    if (block != SeatBlock.none) return ApiError(code: block.code!);
    return _run(
      chairId,
      () => ref
          .read(chairsNowRepositoryProvider)
          .seat(chairId, List.unmodifiable(studentIds)),
    );
  }

  /// Frees busy chair [chairId], then loads the table again. Null on success, otherwise
  /// the error to show.
  Future<ApiError?> free(int chairId) async {
    final s = state.value;
    if (s == null || s.working != null) return null;
    final chair = s.board.chair(chairId);
    if (chair == null) return const ApiError(code: 'not_found');
    if (chair.state != ChairState.busy) {
      return const ApiError(code: 'chair_not_busy');
    }
    return _run(
      chairId,
      () => ref.read(chairsNowRepositoryProvider).free(chairId),
    );
  }

  Future<ApiError?> _run(int chairId, Future<Object?> Function() call) async {
    state = AsyncData(state.value!.copyWith(working: () => chairId));
    try {
      await call();
      await refresh();
      return null;
    } on ApiError catch (error) {
      if (_reloadOn.contains(error.code) || error.statusCode == 404) {
        await refresh();
      }
      return error;
    } finally {
      final now = state.value;
      if (now != null && now.working != null) {
        state = AsyncData(now.copyWith(working: () => null));
      }
    }
  }

  /// The codes that mean the table changed since it was loaded.
  static const _reloadOn = {
    'chair_busy',
    'chair_not_busy',
    'chair_out_of_service',
    'no_session_now',
    'student_already_seated',
  };
}

final chairBoardViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<ChairBoardViewModel, ChairBoardState, int>(
      ChairBoardViewModel.new,
      retry: noChairsNowRetry,
    );
