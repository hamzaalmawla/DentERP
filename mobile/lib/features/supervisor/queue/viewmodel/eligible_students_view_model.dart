import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/scheduling.dart';
import 'diagnosis_queue_providers.dart';

/// The students a waiting patient of one clinic can be given to (SV-03, BR-05): those
/// enrolled this term in a course run in the clinic, searched by name or university ID.
class EligibleStudents {
  const EligibleStudents({required this.students, this.search = ''});

  final List<SeatableStudent> students;

  /// The search the list answers; empty for the default list.
  final String search;
}

/// The eligible students of clinic [clinicId]. [search] asks the server again; a blank
/// search shows the default list. Only the answer to the latest search is shown.
class EligibleStudentsViewModel extends AsyncNotifier<EligibleStudents> {
  EligibleStudentsViewModel(this.clinicId);

  final int clinicId;
  int _request = 0;

  @override
  Future<EligibleStudents> build() => _load('');

  /// Shows the students matching [text] (name or university ID).
  Future<void> search(String text) => _show(text.trim());

  /// Loads the current search again (retry after a failure).
  Future<void> retry() => _show(_lastSearch);

  String _lastSearch = '';

  Future<void> _show(String search) async {
    final request = ++_request;
    _lastSearch = search;
    state = const AsyncLoading<EligibleStudents>();
    final next = await AsyncValue.guard(() => _load(search));
    if (request == _request) state = next;
  }

  Future<EligibleStudents> _load(String search) async {
    final students = await ref
        .read(diagnosisQueueRepositoryProvider)
        .eligibleStudents(clinicId, search: search.isEmpty ? null : search);
    return EligibleStudents(
      students: List.unmodifiable(students),
      search: search,
    );
  }
}

final eligibleStudentsViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<EligibleStudentsViewModel, EligibleStudents, int>(
      EligibleStudentsViewModel.new,
      retry: noDiagnosisQueueRetry,
    );
