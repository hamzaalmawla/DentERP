import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/patients.dart';
import 'diagnosis_form.dart';

/// A draft or a returned diagnosis; a submitted or approved one is locked.
bool isEditable(DiagnosisStatus status) =>
    status == DiagnosisStatus.draft || status == DiagnosisStatus.returned;

/// The diagnosis as the phone keeps it (`diagnosis_drafts.payload`): the student's answers,
/// and what the phone last knew of the server's draft, which tells whether that draft has
/// changed since. It also holds what the wizard shows without a network: the patient's name
/// and alerts, and the supervisor's comment.
class LocalDraft {
  const LocalDraft({
    required this.studentId,
    required this.patientName,
    required this.alerts,
    required this.status,
    required this.returnComment,
    required this.form,
    required this.onServer,
    this.sent,
    this.synced = true,
    this.replaced = false,
  });

  /// [diagnosis] as the server has it, with nothing changed on the phone.
  factory LocalDraft.ofServer(Diagnosis diagnosis, PatientRecord patient) {
    final form = DiagnosisForm.fromDiagnosis(diagnosis);
    return LocalDraft(
      studentId: diagnosis.studentId,
      patientName: patient.patient.fullName,
      alerts: patient.alerts,
      status: diagnosis.status,
      returnComment: diagnosis.returnComment,
      form: form,
      onServer: form,
    );
  }

  /// The stored payload of student [studentId], who has a column of their own.
  factory LocalDraft.fromJson(
    Map<String, dynamic> json, {
    required int studentId,
  }) {
    DiagnosisForm form(String key) =>
        DiagnosisForm.fromJson(json[key] as Map<String, dynamic>);
    return LocalDraft(
      studentId: studentId,
      patientName: json['patient_name'] as String,
      alerts: [
        for (final row in json['alerts'] as List<dynamic>)
          MedicalAlert.fromJson(row as Map<String, dynamic>),
      ],
      status: DiagnosisStatus.values.firstWhere(
        (s) => s.json == json['status'],
        orElse: () => DiagnosisStatus.unknown,
      ),
      returnComment: json['return_comment'] as String,
      form: form('form'),
      onServer: form('on_server'),
      sent: json['sent'] == null ? null : form('sent'),
      synced: json['synced'] as bool,
      replaced: json['replaced'] as bool,
    );
  }

  /// Whose answers these are: shown to and sent for this student only.
  final int studentId;
  final String patientName;

  /// The alerts the patient's record had.
  final List<MedicalAlert> alerts;
  final DiagnosisStatus status;

  /// Why the supervisor returned it; empty when they did not.
  final String returnComment;

  /// The student's answers.
  final DiagnosisForm form;

  /// The server's draft as the phone last saw it.
  final DiagnosisForm onServer;

  /// Answers sent without an answer from the server yet: they may have arrived.
  final DiagnosisForm? sent;

  /// Whether the server has the answers of [form].
  final bool synced;

  /// Answers that were not sent were replaced by the server's newer draft, and the student
  /// has not read it yet.
  final bool replaced;

  int get diagnosisId => form.diagnosisId;
  int get patientId => form.patientId;
  bool get canEdit => isEditable(status);

  /// Whether deleting this draft would lose something: answers the server does not have,
  /// the notice that answers were replaced, or the supervisor chosen for a diagnosis that is
  /// not submitted. Logout keeps it then; otherwise the server's draft is the same.
  bool get isNeeded =>
      !synced ||
      replaced ||
      (canEdit && form.supervisorId != onServer.supervisorId);

  /// This draft after the server answered with [server]. The API sends no time of the last
  /// change, so the server's draft is newer when it is neither what the phone last saw nor
  /// what it last sent. It then replaces the answers here, all of them (to be confirmed: no
  /// merging), and so does one that is locked meanwhile.
  LocalDraft reconciledWith(Diagnosis server, Lookups lookups) {
    final theirs = DiagnosisForm.fromDiagnosis(server);
    if (form.sameOnServer(theirs, lookups)) return _having(server, theirs);
    final arrived = sent?.sameOnServer(theirs, lookups) ?? false;
    final unchanged = arrived || theirs.sameOnServer(onServer, lookups);
    if (unchanged && isEditable(server.status)) {
      return _having(
        server,
        theirs,
        // Not there yet, but it can still arrive.
        sent: arrived ? null : sent,
        synced: false,
      );
    }
    return _having(
      server,
      theirs,
      form: theirs.copyWith(
        step: form.step,
        removedMediaIds: form.removedMediaIds,
        supervisorId: form.supervisorId,
      ),
      replaced: replaced || !form.sameOnServer(onServer, lookups),
    );
  }

  /// This draft after the server saved [request] and answered with [saved].
  LocalDraft savedAs(
    Diagnosis saved,
    DiagnosisForm request,
    Lookups lookups,
  ) => _having(
    saved,
    DiagnosisForm.fromDiagnosis(saved),
    synced: form.sameOnServer(request, lookups),
  );

  LocalDraft _having(
    Diagnosis server,
    DiagnosisForm onServer, {
    DiagnosisForm? form,
    DiagnosisForm? sent,
    bool synced = true,
    bool? replaced,
  }) => LocalDraft(
    studentId: studentId,
    patientName: patientName,
    alerts: alerts,
    status: server.status,
    returnComment: server.returnComment,
    form: form ?? this.form.withPlanIdsOf(onServer),
    onServer: onServer,
    sent: sent,
    synced: synced,
    replaced: replaced ?? this.replaced,
  );

  LocalDraft copyWith({
    DiagnosisStatus? status,
    DiagnosisForm? form,
    DiagnosisForm? sent,
    bool? synced,
    bool? replaced,
    String? patientName,
    List<MedicalAlert>? alerts,
  }) => LocalDraft(
    studentId: studentId,
    patientName: patientName ?? this.patientName,
    alerts: alerts ?? this.alerts,
    status: status ?? this.status,
    returnComment: returnComment,
    form: form ?? this.form,
    onServer: onServer,
    sent: sent ?? this.sent,
    synced: synced ?? this.synced,
    replaced: replaced ?? this.replaced,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'patient_name': patientName,
    'alerts': [for (final alert in alerts) alert.toJson()],
    'status': status.json,
    'return_comment': returnComment,
    'form': form.toJson(),
    'on_server': onServer.toJson(),
    'sent': sent?.toJson(),
    'synced': synced,
    'replaced': replaced,
  };
}
