import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/shared/clinical/clinical.dart';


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
}
