import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/l10n/digits.dart';

import '../../shared/widgets/harness.dart';

/// Gap G18: one kind of digits (0 to 9) in both languages, as in the file numbers, the chair
/// numbers and the grades.
void main() {
  testWidgets('dates and times in Arabic are written with the digits 0 to 9', (
    tester,
  ) async {
    useOneKindOfDigits();
    late String timeOfDay;
    // The harness loads the Arabic date texts of Flutter, as the app does.
    await tester.pumpWidget(
      harness(
        Builder(
          builder: (context) {
            timeOfDay = const TimeOfDay(hour: 14, minute: 15).format(context);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final time = DateTime(2026, 12, 20, 14, 15);

    for (final shown in [
      timeOfDay,
      DateFormat.Hm('ar').format(time),
      DateFormat.yMMMd('ar').add_Hm().format(time),
      DateFormat.MMMMEEEEd('ar').format(time),
    ]) {
      expect(shown, matches(RegExp('[0-9]')));
      expect(shown, isNot(contains(RegExp('[\u0660-\u0669]'))));
    }
    expect(DateFormat.Hm('ar').format(time), '14:15');
  });
}
