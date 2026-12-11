import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/patients.dart';
import '../model/alerts_first.dart';
import 'patients_providers.dart';

/// What the My patients screen shows.
class MyPatientsState {
  const MyPatientsState({
    required this.rows,
    required this.page,
    required this.hasMore,
    this.search = '',
    this.loadingMore = false,
  });

  /// Every loaded patient, those with medical alerts first.
  final List<PatientRow> rows;

  /// The last page loaded.
  final int page;

  /// The server has another page.
  final bool hasMore;

  final String search;
  final bool loadingMore;

  MyPatientsState copyWith({List<PatientRow>? rows, int? page, bool? hasMore, bool? loadingMore}) =>
      MyPatientsState(
        rows: rows ?? this.rows,
        page: page ?? this.page,
        hasMore: hasMore ?? this.hasMore,
        search: search,
        loadingMore: loadingMore ?? this.loadingMore,
      );
}

/// My patients (ST-03): the patients assigned to me, medical alerts first.
class MyPatientsViewModel extends AsyncNotifier<MyPatientsState> {
  String _search = '';

  @override
  Future<MyPatientsState> build() => _firstPage();

  Future<MyPatientsState> _firstPage() async {
    final result = await ref
        .read(patientsRepositoryProvider)
        .myPatients(search: _search.isEmpty ? null : _search);
    return MyPatientsState(
      rows: sortAlertsFirst(result.results),
      page: 1,
      hasMore: result.next != null,
      search: _search,
    );
  }

  /// Loads the list again from the first page (pull to refresh, retry).
  Future<void> refresh() async {
    state = const AsyncLoading<MyPatientsState>();
    state = await AsyncValue.guard(_firstPage);
  }

  /// Asks the server for the patients matching [text].
  Future<void> search(String text) async {
    _search = text.trim();
    await refresh();
  }

  /// Appends the next page; the whole list stays alerts first.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final result = await ref
          .read(patientsRepositoryProvider)
          .myPatients(
            page: current.page + 1,
            search: current.search.isEmpty ? null : current.search,
          );
      state = AsyncData(
        current.copyWith(
          rows: sortAlertsFirst([...current.rows, ...result.results]),
          page: current.page + 1,
          hasMore: result.next != null,
          loadingMore: false,
        ),
      );
    } catch (error, stack) {
      state = AsyncError<MyPatientsState>(error, stack);
    }
  }
}

final myPatientsViewModelProvider =
    AsyncNotifierProvider.autoDispose<MyPatientsViewModel, MyPatientsState>(
      MyPatientsViewModel.new,
      retry: noAutomaticRetry,
    );
