import 'dart:convert';

import '../../../../shared/clinical/clinical.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import 'wizard_step.dart';

/// The yes and the no of a yes / no question, as the API sends them.
const answerYes = 'yes';
const answerNo = 'no';

/// The longest texts the API takes: a section's text, and a note, a detail or an answer.
const sectionTextMaxLength = 2000;
const noteMaxLength = 500;

/// Everything the student has filled in, and where they are in the wizard: the one
/// serialisable state of the diagnosis wizard. [toJson] / [DiagnosisForm.fromJson] keep
/// it whole, so the local draft (`LocalDraft`) stores it as it is.
class DiagnosisForm {
  const DiagnosisForm({
    required this.diagnosisId,
    required this.patientId,
    required this.clinicId,
    this.step = WizardStep.complaint,
    this.chiefComplaint = '',
    this.medicalHistory = const [],
    this.toothFindings = const [],
    this.softTissueFindings = const [],
    this.softTissueNotes = '',
    this.indexScores = const [],
    this.xrayFindings = '',
    this.xrayMediaIds = const [],
    this.removedMediaIds = const [],
    this.diagnosisText = '',
    this.planItems = const [],
    this.supervisorId,
  });

  /// The sections of [diagnosis] as the server has them, at the first step. The
  /// supervisor is chosen again for each submission.
  factory DiagnosisForm.fromDiagnosis(Diagnosis diagnosis) => DiagnosisForm(
    diagnosisId: diagnosis.id,
    patientId: diagnosis.patientId,
    clinicId: diagnosis.clinicId,
    chiefComplaint: diagnosis.chiefComplaint,
    medicalHistory: diagnosis.medicalHistory,
    toothFindings: diagnosis.toothFindings,
    softTissueFindings: diagnosis.softTissueFindings,
    softTissueNotes: diagnosis.softTissueNotes,
    indexScores: diagnosis.indexScores,
    xrayFindings: diagnosis.xrayFindings,
    xrayMediaIds: diagnosis.xrayMediaIds,
    diagnosisText: diagnosis.diagnosisText,
    planItems: planEntriesOf(diagnosis),
  );

  factory DiagnosisForm.fromJson(Map<String, dynamic> json) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) read) => [
      for (final row in json[key] as List<dynamic>)
        read(row as Map<String, dynamic>),
    ];
    List<int> ids(String key) => (json[key] as List<dynamic>).cast<int>();
    return DiagnosisForm(
      diagnosisId: json['diagnosis_id'] as int,
      patientId: json['patient_id'] as int,
      clinicId: json['clinic_id'] as int,
      step: WizardStep.values.byName(json['step'] as String),
      chiefComplaint: json['chief_complaint'] as String,
      medicalHistory: list('medical_history', HistoryAnswer.fromJson),
      toothFindings: list('tooth_findings', ToothFinding.fromJson),
      softTissueFindings: list(
        'soft_tissue_findings',
        SoftTissueFinding.fromJson,
      ),
      softTissueNotes: json['soft_tissue_notes'] as String,
      indexScores: list('index_scores', IndexScore.fromJson),
      xrayFindings: json['xray_findings'] as String,
      xrayMediaIds: ids('xray_media_ids'),
      removedMediaIds: ids('removed_media_ids'),
      diagnosisText: json['diagnosis_text'] as String,
      planItems: list('plan_items', PlanEntryRequest.fromJson),
      supervisorId: json['supervisor_id'] as int?,
    );
  }

  /// The server's diagnosis, its patient and its clinic (whose supervisors may review it).
  final int diagnosisId;
  final int patientId;
  final int clinicId;

  /// Where the student is.
  final WizardStep step;

  final String chiefComplaint;

  /// The answers given so far; a question without one is not answered.
  final List<HistoryAnswer> medicalHistory;
  final List<ToothFinding> toothFindings;

  /// The sites examined so far; a site without a row is not examined.
  final List<SoftTissueFinding> softTissueFindings;
  final String softTissueNotes;
  final List<IndexScore> indexScores;
  final String xrayFindings;

  /// The uploaded X-rays of the diagnosis, by media id.
  final List<int> xrayMediaIds;

  /// Uploaded X-rays the student took off again. The upload queue keeps an uploaded item,
  /// so without this list the image would come back.
  final List<int> removedMediaIds;
  final String diagnosisText;
  final List<PlanEntryRequest> planItems;

  /// Who the diagnosis is sent to.
  final int? supervisorId;

  static List<PlanEntryRequest> planEntriesOf(Diagnosis diagnosis) => [
    for (final item in diagnosis.planItems)
      PlanEntryRequest(
        id: item.id,
        treatmentTypeId: item.treatmentTypeId,
        teeth: item.teeth,
        note: item.note,
      ),
  ];

  HistoryAnswer? answerOf(int itemId) {
    for (final answer in medicalHistory) {
      if (answer.itemId == itemId) return answer;
    }
    return null;
  }

  SoftTissueFinding? findingOf(int siteId) {
    for (final finding in softTissueFindings) {
      if (finding.siteId == siteId) return finding;
    }
    return null;
  }

  /// This form with [answer] in place of the question's earlier one.
  DiagnosisForm withAnswer(HistoryAnswer answer) => copyWith(
    medicalHistory: [
      for (final a in medicalHistory)
        if (a.itemId != answer.itemId) a,
      answer,
    ],
  );

  /// This form with [finding] in place of the site's earlier one.
  DiagnosisForm withFinding(SoftTissueFinding finding) => copyWith(
    softTissueFindings: [
      for (final f in softTissueFindings)
        if (f.siteId != finding.siteId) f,
      finding,
    ],
  );

  /// The PATCH /diagnoses/{id}/ body: every section. Rows whose question, code, site or
  /// index is no longer in [lookups] are left out, because the server refuses them. A text
  /// question left blank is sent as a blank answer: the server counts a question as
  /// answered once it has a row.
  DraftUpdateRequest toRequest(Lookups lookups) {
    final codes = {for (final code in lookups.toothCodes) code.id};
    final definitions = {for (final d in lookups.indexDefinitions) d.id: d};
    return DraftUpdateRequest(
      chiefComplaint: chiefComplaint.trim(),
      medicalHistory: [
        for (final item in lookups.medicalHistoryItems)
          ?_answerToSend(item, answerOf(item.id)),
      ],
      toothFindings: [
        for (final finding in toothFindings)
          if (codes.contains(finding.codeId)) finding,
      ],
      softTissueFindings: [
        for (final site in lookups.softTissueSites)
          if (findingOf(site.id) case final finding?)
            finding.copyWith(note: finding.isNormal ? '' : finding.note.trim()),
      ],
      softTissueNotes: softTissueNotes.trim(),
      indexScores: [
        for (final score in indexScores)
          if (definitions[score.definitionId] case final definition?
              when isScoreInRange(definition, score.score))
            score,
      ],
      xrayFindings: xrayFindings.trim(),
      xrayMediaIds: xrayMediaIds,
      diagnosisText: diagnosisText.trim(),
      planItems: [
        for (final item in planItems)
          item.copyWith(
            teeth: [...?item.teeth]..sort(),
            note: item.note.trim(),
          ),
      ],
    );
  }

  /// Whether the server holds the same in both: what [toRequest] sends, whatever the order
  /// of the rows and the ids of the plan items. The step, the supervisor and the X-rays
  /// taken off are kept on the phone only.
  bool sameOnServer(DiagnosisForm other, Lookups lookups) =>
      _serverKey(lookups) == other._serverKey(lookups);

  String _serverKey(Lookups lookups) => jsonEncode({
    for (final MapEntry(:key, :value) in toRequest(lookups).toJson().entries)
      key: value is! List
          ? value
          : ([
              for (final row in value)
                jsonEncode(row is Map ? ({...row}..remove('id')) : row),
            ]..sort()),
  });

  /// This form with the ids the server gave to the plan items of [saved]: a new item that
  /// is there already is changed from now on, not added again.
  DiagnosisForm withPlanIdsOf(DiagnosisForm saved) {
    if (planItems.every((item) => item.id != null)) return this;
    final mine = {for (final item in planItems) ?item.id};
    final given = [
      for (final item in saved.planItems)
        if (!mine.contains(item.id)) item,
    ];
    PlanEntryRequest withId(PlanEntryRequest item) {
      if (item.id != null) return item;
      final found = given.indexWhere((g) => _samePlanItem(g, item));
      return found < 0 ? item : item.copyWith(id: given.removeAt(found).id);
    }

    return copyWith(planItems: planItems.map(withId).toList());
  }

  static bool _samePlanItem(PlanEntryRequest a, PlanEntryRequest b) =>
      a.treatmentTypeId == b.treatmentTypeId &&
      a.note.trim() == b.note.trim() &&
      ([...?a.teeth]..sort()).join(',') == ([...?b.teeth]..sort()).join(',');

  static HistoryAnswer? _answerToSend(
    MedicalHistoryItem item,
    HistoryAnswer? answer,
  ) {
    if (!isYesNo(item)) {
      return HistoryAnswer(
        itemId: item.id,
        answer: answer?.answer.trim() ?? '',
      );
    }
    if (answer == null) return null;
    final keepsDetails =
        item.answerType == AnswerType.yesNoDetails &&
        answer.answer == answerYes;
    return answer.copyWith(details: keepsDetails ? answer.details.trim() : '');
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'diagnosis_id': diagnosisId,
    'patient_id': patientId,
    'clinic_id': clinicId,
    'step': step.name,
    'chief_complaint': chiefComplaint,
    'medical_history': [for (final row in medicalHistory) row.toJson()],
    'tooth_findings': [for (final row in toothFindings) row.toJson()],
    'soft_tissue_findings': [
      for (final row in softTissueFindings) row.toJson(),
    ],
    'soft_tissue_notes': softTissueNotes,
    'index_scores': [for (final row in indexScores) row.toJson()],
    'xray_findings': xrayFindings,
    'xray_media_ids': xrayMediaIds,
    'removed_media_ids': removedMediaIds,
    'diagnosis_text': diagnosisText,
    'plan_items': [for (final row in planItems) row.toJson()],
    'supervisor_id': supervisorId,
  };

  DiagnosisForm copyWith({
    WizardStep? step,
    String? chiefComplaint,
    List<HistoryAnswer>? medicalHistory,
    List<ToothFinding>? toothFindings,
    List<SoftTissueFinding>? softTissueFindings,
    String? softTissueNotes,
    List<IndexScore>? indexScores,
    String? xrayFindings,
    List<int>? xrayMediaIds,
    List<int>? removedMediaIds,
    String? diagnosisText,
    List<PlanEntryRequest>? planItems,
    int? supervisorId,
  }) => DiagnosisForm(
    diagnosisId: diagnosisId,
    patientId: patientId,
    clinicId: clinicId,
    step: step ?? this.step,
    chiefComplaint: chiefComplaint ?? this.chiefComplaint,
    medicalHistory: medicalHistory ?? this.medicalHistory,
    toothFindings: toothFindings ?? this.toothFindings,
    softTissueFindings: softTissueFindings ?? this.softTissueFindings,
    softTissueNotes: softTissueNotes ?? this.softTissueNotes,
    indexScores: indexScores ?? this.indexScores,
    xrayFindings: xrayFindings ?? this.xrayFindings,
    xrayMediaIds: xrayMediaIds ?? this.xrayMediaIds,
    removedMediaIds: removedMediaIds ?? this.removedMediaIds,
    diagnosisText: diagnosisText ?? this.diagnosisText,
    planItems: planItems ?? this.planItems,
    supervisorId: supervisorId ?? this.supervisorId,
  );

  /// Whether both hold the same answers, whatever step each is at.
  bool sameAnswersAs(DiagnosisForm other) =>
      copyWith(step: other.step) == other;

  String get _key => jsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is DiagnosisForm && other._key == _key;

  @override
  int get hashCode => _key.hashCode;

  @override
  String toString() => 'DiagnosisForm($_key)';
}

/// Whether [item] is answered with yes or no; any other question takes a text.
bool isYesNo(MedicalHistoryItem item) =>
    item.answerType == AnswerType.yesNo ||
    item.answerType == AnswerType.yesNoDetails;
