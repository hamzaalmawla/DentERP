import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/scheduling.dart';
import '../model/patient_transfer.dart';
import 'transfer_providers.dart';

/// Moves patient [patientId] to another student with a reason (SV-09, US-17). The open
/// cases and the diagnosis in progress go with the patient; approved steps stay credited
/// to the old student and an approved diagnosis stays with its writer (the server does
/// both). One request is sent per transfer.
class PatientTransferViewModel extends AsyncNotifier<PatientTransferForm> {
  PatientTransferViewModel(this.patientId);

  final int patientId;

  @override
  Future<PatientTransferForm> build() async {
    final previous = state.value;
    final repository = ref.read(transferRepositoryProvider);
    final record = repository.patient(patientId);
    final clinics = repository.clinics();
    // Waits for both; the first failure (an `ApiError`) is thrown as it is.
    await Future.wait<Object?>([record, clinics]);
    final form = buildTransferForm(
      record: await record,
      clinics: await clinics,
    );
    // A reload keeps the clinic the supervisor chose.
    return form.clinics.any((c) => c.id == previous?.clinicId)
        ? form.copyWith(clinicId: () => previous!.clinicId)
        : form;
  }

  /// Loads the patient again (retry, or after the server said the assignments changed).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }

  /// Chooses the student who gives the patient up (when several students have them).
  void selectFromStudent(int studentId) => _edit(
    (form) => form.current.any((s) => s.studentId == studentId)
        ? form.copyWith(fromStudentId: () => studentId)
        : form,
  );

  /// Chooses the clinic whose students are offered. The new student, chosen from another
  /// clinic's list, is kept: the server checks that they are in my scope.
  void selectClinic(int clinicId) => _edit(
    (form) => form.clinics.any((c) => c.id == clinicId)
        ? form.copyWith(clinicId: () => clinicId)
        : form,
  );

  /// Chooses the new student.
  void selectStudent(SeatableStudent student) =>
      _edit((form) => form.copyWith(toStudent: () => student));

  void _edit(PatientTransferForm Function(PatientTransferForm form) change) {
    final form = state.value;
    if (form == null || form.submitting || form.done != null) return;
    state = AsyncData(change(form));
  }

  /// Sends the transfer with [reason]. Null on success (the form then holds the transfer),
  /// otherwise the error to show. The checks the server makes on what the app already
  /// knows are made here first and send nothing: a blank reason is `reason_required`, a
  /// reason over 500 characters `reason_too_long`, no chosen old student when several have
  /// the patient `from_student_required`, no new student `not_a_student`, and the same
  /// student `same_student`. A second call while one runs, or after the transfer, sends
  /// nothing. When the patient's students changed meanwhile, the patient is loaded again.
  Future<ApiError?> submit(String reason) async {
    final form = state.value;
    if (form == null || form.submitting || form.done != null) return null;
    final problem = _problem(form, reason);
    if (problem != null) return problem;
    state = AsyncData(form.copyWith(submitting: true));
    final Transfer transfer;
    try {
      transfer = await ref
          .read(transferRepositoryProvider)
          .transfer(
            patientId,
            TransferRequest(
              toStudentId: form.toStudent!.id,
              reason: tidyReason(reason),
              // Sent only when several students have the patient, as the API asks.
              fromStudentId: form.needsFromStudent
                  ? form.effectiveFromStudentId
                  : null,
            ),
          );
    } on ApiError catch (error) {
      if (_reloadOn.contains(error.code) || error.statusCode == 404) {
        await refresh();
      } else {
        final now = state.value;
        if (now != null) state = AsyncData(now.copyWith(submitting: false));
      }
      return error;
    }
    final now = state.value ?? form;
    state = AsyncData(now.copyWith(submitting: false, done: () => transfer));
    return null;
  }

  /// The error [submit] would return without asking the server, or null when the transfer
  /// can be sent. The view checks before asking for confirmation.
  ApiError? check(String reason) {
    final form = state.value;
    return form == null ? null : _problem(form, reason);
  }

  static ApiError? _problem(PatientTransferForm form, String reason) {
    final text = tidyReason(reason);
    final from = form.effectiveFromStudentId;
    final to = form.toStudent;
    final String? problem;
    if (text.isEmpty) {
      problem = reasonRequired;
    } else if (text.length > transferReasonMaxLength) {
      problem = reasonTooLong;
    } else if (form.current.isEmpty) {
      problem = noActiveAssignment;
    } else if (from == null) {
      problem = fromStudentRequired;
    } else if (to == null) {
      problem = notAStudent;
    } else if (to.id == from) {
      problem = sameStudent;
    } else {
      problem = null;
    }
    return problem == null ? null : ApiError(code: problem);
  }

  /// The codes that mean the patient's students changed since the form was loaded.
  static const _reloadOn = {fromStudentRequired, noActiveAssignment};
}

/// The API's code for a new student who is not an active student.
const notAStudent = 'not_a_student';

final patientTransferViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<PatientTransferViewModel, PatientTransferForm, int>(
      PatientTransferViewModel.new,
      retry: noTransferRetry,
    );
