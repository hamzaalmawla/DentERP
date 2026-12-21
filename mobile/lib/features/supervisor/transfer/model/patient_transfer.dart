import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/scheduling.dart';

/// A student who has the patient now: their active assignments, grouped.
class CurrentStudent {
  const CurrentStudent({
    required this.studentId,
    required this.diagnosis,
    required this.caseIds,
    this.nameAr = '',
    this.nameEn = '',
  });

  final int studentId;

  /// The student's names as the patient record gives them (P1.17); empty when unknown.
  final String nameAr;
  final String nameEn;

  /// The student has the patient for a diagnosis.
  final bool diagnosis;

  /// The cases the student treats the patient for (open cases; they move with the patient).
  final List<int> caseIds;
}

/// The students of [assignments], by student ID.
List<CurrentStudent> currentStudentsOf(List<Assignment> assignments) {
  final diagnosis = <int, bool>{};
  final cases = <int, List<int>>{};
  final names = <int, (String, String)>{};
  for (final assignment in assignments) {
    final id = assignment.studentId;
    final (ar, en) = names[id] ?? ('', '');
    names[id] = (
      ar.isEmpty ? assignment.studentNameAr.trim() : ar,
      en.isEmpty ? assignment.studentNameEn.trim() : en,
    );
    diagnosis[id] =
        (diagnosis[id] ?? false) ||
        assignment.purpose == AssignmentPurpose.diagnosis;
    final list = cases.putIfAbsent(id, () => []);
    final caseId = assignment.caseId;
    if (caseId != null && !list.contains(caseId)) list.add(caseId);
  }
  final ids = diagnosis.keys.toList()..sort();
  return [
    for (final id in ids)
      CurrentStudent(
        studentId: id,
        diagnosis: diagnosis[id]!,
        caseIds: List.unmodifiable(cases[id]!..sort()),
        nameAr: names[id]!.$1,
        nameEn: names[id]!.$2,
      ),
  ];
}

/// The transfer form of one patient (SV-09, US-17): who has the patient now, which of them
/// gives the patient up (asked only when several students have the patient), the clinic
/// whose students are offered, the new student, and the transfer once it is done.
class PatientTransferForm {
  const PatientTransferForm({
    required this.record,
    required this.current,
    required this.clinics,
    this.fromStudentId,
    this.clinicId,
    this.toStudent,
    this.submitting = false,
    this.done,
  });

  final PatientRecord record;

  /// The students who have the patient now, by ID.
  final List<CurrentStudent> current;

  /// The clinics the new student may come from (diagnosis and treatment clinics), by number.
  final List<ClinicWithChairs> clinics;

  /// The student chosen to give the patient up; null until chosen when several have them.
  final int? fromStudentId;

  /// The clinic whose students are offered; null until chosen.
  final int? clinicId;

  /// The new student; null until chosen.
  final SeatableStudent? toStudent;

  /// The transfer request runs now.
  final bool submitting;

  /// The transfer, once the server made it.
  final Transfer? done;

  /// Several students have the patient: the supervisor must say which one gives them up.
  bool get needsFromStudent => current.length > 1;

  /// The student who gives the patient up: the only one, or the one chosen.
  int? get effectiveFromStudentId => current.length == 1
      ? current.single.studentId
      : current.any((s) => s.studentId == fromStudentId)
      ? fromStudentId
      : null;

  /// The open cases that move with the patient (those of the student giving them up).
  List<int> get movingCaseIds {
    final from = effectiveFromStudentId;
    return [
      for (final student in current)
        if (student.studentId == from) ...student.caseIds,
    ];
  }

  /// Everything the server needs is chosen and nothing runs: the button is enabled (the
  /// reason is checked on submit, so a blank one shows its message).
  bool get canSubmit =>
      done == null &&
      !submitting &&
      effectiveFromStudentId != null &&
      toStudent != null &&
      toStudent!.id != effectiveFromStudentId;

  PatientTransferForm copyWith({
    PatientRecord? record,
    List<CurrentStudent>? current,
    int? Function()? fromStudentId,
    int? Function()? clinicId,
    SeatableStudent? Function()? toStudent,
    bool? submitting,
    Transfer? Function()? done,
  }) => PatientTransferForm(
    record: record ?? this.record,
    current: current ?? this.current,
    clinics: clinics,
    fromStudentId: fromStudentId != null ? fromStudentId() : this.fromStudentId,
    clinicId: clinicId != null ? clinicId() : this.clinicId,
    toStudent: toStudent != null ? toStudent() : this.toStudent,
    submitting: submitting ?? this.submitting,
    done: done != null ? done() : this.done,
  );
}

/// Builds the form from GET /patients/{id}/ and GET /clinics/. Lab clinics have no
/// patients, so they are left out; the clinics come by number.
PatientTransferForm buildTransferForm({
  required PatientRecord record,
  required List<ClinicWithChairs> clinics,
}) {
  final options = [
    for (final clinic in clinics)
      if (clinic.type != ClinicType.lab) clinic,
  ]..sort(byClinicNumber);
  return PatientTransferForm(
    record: record,
    current: List.unmodifiable(currentStudentsOf(record.assignments)),
    clinics: List.unmodifiable(options),
  );
}

/// Clinic numbers in numeric order when both are numbers ("2" before "10"), else as text.
int byClinicNumber(ClinicWithChairs a, ClinicWithChairs b) {
  final x = int.tryParse(a.number);
  final y = int.tryParse(b.number);
  final byNumber = (x != null && y != null)
      ? x.compareTo(y)
      : a.number.compareTo(b.number);
  return byNumber != 0 ? byNumber : a.id.compareTo(b.id);
}

/// The longest reason the server accepts.
const transferReasonMaxLength = 500;

/// The API's codes for the checks the app also makes before sending.
const reasonRequired = 'reason_required';
const reasonTooLong = 'reason_too_long';
const fromStudentRequired = 'from_student_required';
const sameStudent = 'same_student';

/// The API's code for a patient that no student has any more (moved meanwhile).
const noActiveAssignment = 'no_active_assignment';

/// The reason with its spaces tidied, as the server stores it.
String tidyReason(String reason) =>
    reason.trim().replaceAll(RegExp(r'\s+'), ' ');
