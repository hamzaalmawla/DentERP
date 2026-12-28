import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/theme/app_theme.dart';
import 'package:spu_dental/core/theme/book_pages_border.dart';

void main() {
  const border = BookPagesBorder();
  const bar = Rect.fromLTWH(0, 0, 390, 106);

  test('the pages stay inside the last pixels of the bar', () {
    final path = border.getOuterPath(bar);
    for (var x = 1.0; x < bar.width; x += 5) {
      expect(path.contains(Offset(x, bar.bottom - BookPagesBorder.depth)), isTrue, reason: 'x=$x');
      expect(path.contains(Offset(x, bar.bottom + 1)), isFalse, reason: 'x=$x');
    }
  });

  test('the spine is lower than the pages, and both sides are the same', () {
    final path = border.getOuterPath(bar);
    final y = bar.bottom - 6;
    expect(path.contains(Offset(bar.center.dx, y)), isTrue);
    expect(path.contains(Offset(bar.width * .25, y)), isFalse);
    expect(path.contains(Offset(bar.width * .75, y)), isFalse);
  });

  testWidgets('every app bar has the pages and room for them', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(appBar: AppBar(title: const Text('عنوان')), body: const Text('body')),
      ),
    );
    final bar = tester.getRect(find.byType(AppBar));
    expect(AppTheme.light().appBarTheme.shape, isA<BookPagesBorder>());
    expect(
      tester.getRect(find.text('عنوان')).bottom,
      lessThanOrEqualTo(bar.bottom - BookPagesBorder.depth),
    );
    expect(tester.getRect(find.text('body')).top, greaterThanOrEqualTo(bar.bottom));
  });
}
