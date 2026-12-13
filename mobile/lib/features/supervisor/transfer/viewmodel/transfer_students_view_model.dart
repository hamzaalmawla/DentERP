import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/scheduling.dart';
import 'transfer_providers.dart';

/// The students of one clinic a patient can be moved to: those enrolled this term in a
/// course run in the clinic, searched by name or university ID.
class TransferStudents {
  const TransferStudents({required this.students, this.search = ''});

  final List<SeatableStudent> students;

  /// The search the list answers; empty for the default list.
  final String search;
}

/// The students of clinic [clinicId] for a transfer. [search] asks the server again; a
/// blank search shows the default list. Only the answer to the latest search is shown.
class TransferStudentsViewModel extends AsyncNotifier<TransferStudents> {
  TransferStudentsViewModel(this.clinicId);

  final int clinicId;
  int _request = 0;
  String _lastSearch = '';

  @override
  Future<TransferStudents> build() => _load('');

  /// Shows the students matching [text] (name or university ID).
  Future<void> search(String text) => _show(text.trim());

  /// Loads the current search again (retry after a failure).
  Future<void> retry() => _show(_lastSearch);

  Future<void> _show(String search) async {
    final request = ++_request;
    _lastSearch = search;
    state = const AsyncLoading<TransferStudents>();
    final next = await AsyncValue.guard(() => _load(search));
    if (request == _request) state = next;
  }

  Future<TransferStudents> _load(String search) async {
    final students = await ref
        .read(transferRepositoryProvider)
        .students(clinicId, search: search.isEmpty ? null : search);
    return TransferStudents(
      students: List.unmodifiable(students),
      search: search,
    );
  }
}

final transferStudentsViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<TransferStudentsViewModel, TransferStudents, int>(
      TransferStudentsViewModel.new,
      retry: noTransferRetry,
    );
