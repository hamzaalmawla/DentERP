/// The seven parts of the diagnosis form F1 (ST-05, US-11), in the paper form's order, and
/// the checklist they are opened from, where it is also submitted.
enum WizardStep {
  complaint,
  history,
  chart,
  softTissue,
  indices,
  xrays,
  diagnosis,
  review;

  /// The parts to fill in: every step but the checklist.
  static const List<WizardStep> parts = [
    complaint,
    history,
    chart,
    softTissue,
    indices,
    xrays,
    diagnosis,
  ];

  /// 1 to 7, as shown to the student.
  int get number => index + 1;

  bool get isChecklist => this == review;

  /// The server takes the diagnosis also without this part (docs/decisions.md, P1.4 item 5).
  bool get isOptional => this == chart || this == indices || this == xrays;

  /// The step that fills [section], a section name of the API (`details.sections` and
  /// `details.field` of an error); null for a name that is not a section.
  static WizardStep? ofSection(Object? section) => switch (section) {
    'chief_complaint' => complaint,
    'medical_history' => history,
    'tooth_findings' => chart,
    'soft_tissue_findings' || 'soft_tissue_notes' => softTissue,
    'index_scores' => indices,
    'xray_findings' || 'xray_media_ids' => xrays,
    'diagnosis_text' || 'plan_items' => diagnosis,
    'supervisor_id' => review,
    _ => null,
  };
}
