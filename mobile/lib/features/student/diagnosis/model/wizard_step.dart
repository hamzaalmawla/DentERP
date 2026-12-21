/// The eight steps of the diagnosis form F1 (ST-05, US-11), in the paper form's order.
enum WizardStep {
  complaint,
  history,
  chart,
  softTissue,
  indices,
  xrays,
  diagnosis,
  review;

  /// 1 to 8, as shown to the student.
  int get number => index + 1;

  bool get isFirst => index == 0;
  bool get isLast => index == values.length - 1;

  WizardStep get next => isLast ? this : values[index + 1];
  WizardStep get previous => isFirst ? this : values[index - 1];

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
