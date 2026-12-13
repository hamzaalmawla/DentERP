/// A GET /lookups/ body of [version] whose one department is named [department].
Map<String, Object?> lookupsBody(
  int version, {
  String department = 'التشخيص',
}) => <String, Object?>{
  'version': version,
  'departments': [
    {'id': 1, 'name': department},
  ],
  'case_types': <Object?>[],
  'treatment_types': <Object?>[],
  'tooth_codes': [
    {'id': 1, 'letter': 'C', 'meaning': 'نخر', 'color': '#D32F2F'},
  ],
  'medical_history_items': <Object?>[],
  'soft_tissue_sites': <Object?>[],
  'index_definitions': <Object?>[],
  'checklist_items': <Object?>[],
  'fault_categories': <Object?>[],
  'sessions': <Object?>[],
  'grading_schemes': [
    {
      'id': 1,
      'type': 'numeric',
      'min_value': '0.00',
      'max_value': '100.00',
      'codes': <Object?>[],
    },
    {
      'id': 2,
      'type': 'code',
      'min_value': null,
      'max_value': null,
      'codes': ['A', 'B', 'C'],
    },
    {
      'id': 3,
      'type': 'pass_fail',
      'min_value': null,
      'max_value': null,
      'codes': <Object?>[],
    },
  ],
  'settings': {
    'photo_max_mb': 2,
    'round_morning_start': null,
    'round_morning_end': null,
    'round_afternoon_start': null,
    'round_afternoon_end': null,
  },
};
