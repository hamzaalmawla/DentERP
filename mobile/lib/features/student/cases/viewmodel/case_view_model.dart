import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../shared/lookups/lookups_providers.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/workcards.dart';
import '../model/case_file.dart';
import 'cases_providers.dart';

/// One case of the student with its patient and steps (ST-08).
class CaseViewModel extends AsyncNotifier<CaseFile> {
  CaseViewModel(this.caseId);

  final int caseId;

  @override
  Future<CaseFile> build() async {
    final names = _caseTypeNames(ref.watch(lookupsProvider.future));
    final detail = await ref.read(casesRepositoryProvider).caseDetail(caseId);
    final patient = await _patient(detail.caseRecord.patientId);
    return CaseFile(
      detail: detail,
      patient: patient,
      caseTypeName: (await names)[detail.caseRecord.caseTypeId],
    );
  }

  /// The patient, or null when the student may no longer read them. Any other failure is
  /// the screen's failure: medical alerts are never left out silently.
  Future<PatientRecord?> _patient(int id) async {
    try {
      return await ref.read(casesRepositoryProvider).patient(id);
    } on ApiError catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  /// The case type names by id; empty when the lookups cannot be loaded.
  static Future<Map<int, String>> _caseTypeNames(
    Future<Lookups> lookups,
  ) async {
    try {
      return {for (final type in (await lookups).caseTypes) type.id: type.name};
    } on Object {
      return const {};
    }
  }

  /// Loads the case again (pull to refresh, or retry after a failure). A failure is shown
  /// by the state, not thrown.
  Future<void> refresh() async {
    if (!ref.mounted) return;
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The error is in the state.
    }
  }

  /// Puts the server's answer for one step in the case, without loading it again.
  void replaceStep(CaseStep step) {
    if (!ref.mounted) return;
    final file = state.value;
    if (file != null) state = AsyncData(file.withStep(step));
  }
}

final caseViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<CaseViewModel, CaseFile, int>(
      CaseViewModel.new,
      retry: noCasesRetry,
    );
