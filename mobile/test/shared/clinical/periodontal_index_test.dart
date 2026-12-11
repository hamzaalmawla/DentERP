import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/shared/clinical/periodontal_index.dart';
import 'package:spu_dental/shared/models/diagnoses.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'clinical_fixtures.dart';

void main() {
  final defs = defaultIndexDefinitions;
  final first = defs.first;

  test('only scores within the definition range (0–3) are accepted', () {
    expect(
      [for (var s = -1; s <= 4; s++) isScoreInRange(first, s)],
      [false, true, true, true, true, false],
    );
    expect(() => setIndexScore(const [], first, 4), throwsRangeError);
    expect(() => setIndexScore(const [], first, -1), throwsRangeError);
  });

  test('setIndexScore sets, replaces and clears one site', () {
    var scores = setIndexScore(const [], first, 2);
    expect(scores, [IndexScore(definitionId: first.id, score: 2)]);
    scores = setIndexScore(scores, first, 3);
    expect(scores, [IndexScore(definitionId: first.id, score: 3)]);
    scores = setIndexScore(scores, first, null);
    expect(scores, isEmpty);
  });

  test('the index is the mean of the scored sites of its kind', () {
    expect(periodontalIndex(defs, const [], IndexKind.calculus), isNull);
    var scores = <IndexScore>[];
    scores = setIndexScore(scores, defs[0], 1);
    scores = setIndexScore(scores, defs[1], 2);
    expect(periodontalIndex(defs, scores, IndexKind.calculus), 1.5);
    expect(periodontalIndex(defs, scores, IndexKind.plaque), isNull);
    scores = setIndexScore(scores, defs[6], 3);
    expect(periodontalIndex(defs, scores, IndexKind.plaque), 3);
    expect(periodontalIndex(defs, scores, IndexKind.calculus), 1.5);
  });

  test('scores out of range or of unknown sites are ignored', () {
    final scores = [
      IndexScore(definitionId: defs[0].id, score: 2),
      IndexScore(definitionId: defs[1].id, score: 9),
      const IndexScore(definitionId: 999, score: 3),
    ];
    expect(periodontalIndex(defs, scores, IndexKind.calculus), 2);
  });

  test('indexKindsOf keeps the order of the configuration', () {
    expect(indexKindsOf(defs), [IndexKind.calculus, IndexKind.plaque]);
    expect(indexKindsOf(defs.reversed), [IndexKind.plaque, IndexKind.calculus]);
  });

  test('formatIndex shows two decimals', () {
    expect(formatIndex(1.5), '1.50');
    expect(formatIndex(4 / 3), '1.33');
  });
}
