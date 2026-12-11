import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/lookups/lookups_providers.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/patients.dart';
import '../model/patient_file.dart';
import 'patients_providers.dart';

/// What the patient record screen shows.
class PatientRecordState {
  const PatientRecordState({required this.file});

  final PatientFile file;

  /// The red banner's items (US-12).
  List<MedicalAlert> get alerts => file.record.alerts;
}

/// The patient record (ST-04) of one of my patients.
class PatientRecordViewModel extends AsyncNotifier<PatientRecordState> {
  PatientRecordViewModel(this.patientId);

  final int patientId;

  @override
  Future<PatientRecordState> build() async =>
      PatientRecordState(file: await ref.read(patientsRepositoryProvider).patientFile(patientId));

  /// Loads the record again (retry after a failure).
  void retry() => ref.invalidateSelf();
}

final patientRecordViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<PatientRecordViewModel, PatientRecordState, int>(
      PatientRecordViewModel.new,
      retry: noAutomaticRetry,
    );

/// Treatment type names by id, from the cached lookups.
class TreatmentNames {
  const TreatmentNames(this._names);

  final Map<int, String> _names;

  /// The name of treatment type [id], or its number while the lookups are not loaded.
  String of(int id) => _names[id] ?? '#$id';
}

/// The plan's treatment type names. The record does not wait for the lookups: until they
/// load (or when they cannot), the plan shows the numbers.
final treatmentNamesProvider = Provider.autoDispose<TreatmentNames>((ref) {
  final lookups = ref.watch(lookupsProvider).value;
  return TreatmentNames({
    for (final type in lookups?.treatmentTypes ?? const <TreatmentType>[]) type.id: type.name,
  });
});
