import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/shared/clinical/tooth3d/mouth_regions.dart';
import 'package:spu_dental/shared/models/enums.dart';

void main() {
  final onModel = MouthArea.values.toSet()..removeAll({MouthArea.other, MouthArea.unknown});

  test('a touch on every part but the skin finds one area, and every area can be touched', () {
    final found = {for (final node in MouthRegions.nodes) node: MouthRegions.areaOf(node)};

    expect(found.entries.where((e) => e.value == null).map((e) => e.key), ['body-0']);
    expect(found.values.nonNulls.toSet(), onModel);
  });

  test('the area on the page and the findings have their own state', () {
    final states = MouthRegions.states(
      area: MouthArea.tongue,
      findings: {MouthArea.tongue, MouthArea.throat},
    );

    expect(states, hasLength(16));
    expect(states.sublist(11, 14), [3, 3, 3]);
    expect(states[15], 1);
    expect(states.take(11), everyElement(0));
  });

  test('a site that is not on the model colours nothing', () {
    expect(
      MouthRegions.states(area: MouthArea.other, findings: {MouthArea.unknown}),
      everyElement(0),
    );
  });
}
