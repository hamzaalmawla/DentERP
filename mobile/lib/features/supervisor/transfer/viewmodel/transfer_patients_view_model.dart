import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/patients.dart';
import 'transfer_providers.dart';

/// The patients a supervisor can transfer: those in my scope, searched on the server.
class TransferPatients {
  const TransferPatients({required this.patients, this.search = ''});

  final List<PatientRow> patients;

  /// The search the list answers; empty for the newest patients.
  final String search;
}

/// Finds the patient to transfer (SV-09). [search] asks the server again; a blank search
/// shows the newest patients. Only the answer to the latest search is shown.
class TransferPatientsViewModel extends AsyncNotifier<TransferPatients> {
  int _request = 0;
  String _lastSearch = '';

  @override
  Future<TransferPatients> build() => _load('');

  /// Shows the patients matching [text] (file number, national ID, name or phone).
  Future<void> search(String text) => _show(text.trim());

  /// Loads the current search again (retry, pull to refresh).
  Future<void> refresh() => _show(_lastSearch);

  Future<void> _show(String search) async {
    final request = ++_request;
    _lastSearch = search;
    state = const AsyncLoading<TransferPatients>();
    final next = await AsyncValue.guard(() => _load(search));
    if (request == _request) state = next;
  }

  Future<TransferPatients> _load(String search) async {
    final patients = await ref
        .read(transferRepositoryProvider)
        .patients(search: search.isEmpty ? null : search);
    return TransferPatients(
      patients: List.unmodifiable(patients),
      search: search,
    );
  }
}

final transferPatientsViewModelProvider =
    AsyncNotifierProvider.autoDispose<
      TransferPatientsViewModel,
      TransferPatients
    >(TransferPatientsViewModel.new, retry: noTransferRetry);
