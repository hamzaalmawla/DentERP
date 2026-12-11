import 'package:spu_dental/shared/models/enums.dart';
import 'package:spu_dental/shared/models/lookups.dart';

/// Tooth codes as the lookup sends them (letters, meanings and colours are configuration).
const toothCodes = <ToothCode>[
  ToothCode(id: 1, letter: 'C', meaning: 'نخر', color: '#D32F2F'),
  ToothCode(id: 2, letter: 'F', meaning: 'حشوة', color: '#1976D2'),
  ToothCode(id: 3, letter: 'M', meaning: 'مفقود', color: '#616161'),
];

/// The default index set (SRS: 16, 11, 26 buccal; 36, 31, 46 lingual; 0–3) for [kind],
/// with ids starting at [firstId].
List<IndexDefinition> indexSet(IndexKind kind, {int firstId = 1}) {
  const sites = <(int, Surface)>[
    (16, Surface.buccal),
    (11, Surface.buccal),
    (26, Surface.buccal),
    (36, Surface.lingual),
    (31, Surface.lingual),
    (46, Surface.lingual),
  ];
  return [
    for (final (i, (tooth, surface)) in sites.indexed)
      IndexDefinition(
        id: firstId + i,
        kind: kind,
        tooth: tooth,
        surface: surface,
        minScore: 0,
        maxScore: 3,
      ),
  ];
}

/// Calculus (ids 1–6) then plaque (ids 7–12).
final defaultIndexDefinitions = <IndexDefinition>[
  ...indexSet(IndexKind.calculus),
  ...indexSet(IndexKind.plaque, firstId: 7),
];
