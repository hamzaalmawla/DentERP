import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/shared/clinical/clinical.dart';

import '../../widgets/harness.dart';
import '../clinical_fixtures.dart';

void main() {
  // The test machine has no Flutter GPU, like a phone that cannot draw the model.
  testWidgets('without a GPU there is no model, and no error reaches the app', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final model = await tester.runAsync(
      () => container.read(toothModelProvider.future),
    );
    expect(model, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without a model the chart shows squares and no 3D switch', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        SingleChildScrollView(
          child: DentalChart(
            codes: toothCodes,
            findings: const [],
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('tooth-46')), findsOneWidget);
    expect(find.byKey(const ValueKey('tooth-view-switch')), findsNothing);
    expect(find.byType(ToothModelView), findsNothing);
  });
}
