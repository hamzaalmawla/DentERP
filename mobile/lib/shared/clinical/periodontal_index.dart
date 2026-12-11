import '../models/diagnoses.dart';
import '../models/enums.dart';
import '../models/lookups.dart';

/// Whether [score] is inside the range configured for [definition]
/// (0–3 by default).
bool isScoreInRange(IndexDefinition definition, int score) =>
    score >= definition.minScore && score <= definition.maxScore;

/// [scores] with the score of [definition] set to [score], or removed when
/// [score] is `null`. Throws a [RangeError] for a score outside the
/// definition's range.
List<IndexScore> setIndexScore(
  List<IndexScore> scores,
  IndexDefinition definition,
  int? score,
) {
  if (score != null) {
    RangeError.checkValueInInterval(
      score,
      definition.minScore,
      definition.maxScore,
      'score',
    );
  }
  final index = scores.indexWhere((s) => s.definitionId == definition.id);
  final updated = [...scores];
  if (score == null) {
    if (index >= 0) updated.removeAt(index);
  } else if (index >= 0) {
    updated[index] = IndexScore(definitionId: definition.id, score: score);
  } else {
    updated.add(IndexScore(definitionId: definition.id, score: score));
  }
  return updated;
}

/// The index of [kind]: the mean score of its scored sites (sum of the scores
/// divided by the number of sites scored), or `null` when none is scored yet.
/// Scores outside a site's range and scores of unknown sites are ignored.
double? periodontalIndex(
  Iterable<IndexDefinition> definitions,
  Iterable<IndexScore> scores,
  IndexKind kind,
) {
  final sites = {
    for (final d in definitions)
      if (d.kind == kind) d.id: d,
  };
  var sum = 0;
  var count = 0;
  for (final s in scores) {
    final site = sites[s.definitionId];
    if (site == null || !isScoreInRange(site, s.score)) continue;
    sum += s.score;
    count++;
  }
  return count == 0 ? null : sum / count;
}

/// The index kinds in [definitions], in the order they are configured.
List<IndexKind> indexKindsOf(Iterable<IndexDefinition> definitions) =>
    definitions.map((d) => d.kind).toSet().toList();

/// An index value as shown to the user: two decimals.
String formatIndex(double value) => value.toStringAsFixed(2);
