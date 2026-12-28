import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks that [number] (`2026-000013`) in [text] is drawn with its year left of the rest, on one
/// line, when the text is laid out in [direction].
void expectFileNumberDrawnInOrder(
  String text,
  String number, {
  TextDirection direction = TextDirection.rtl,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: const TextStyle(fontSize: 14)),
    textDirection: direction,
  )..layout();
  addTearDown(painter.dispose);
  _expectInOrder(text, number, painter.getBoxesForSelection);
}

/// The same for the text widget that [finder] finds, as it is on the screen.
void expectFileNumberDrawnInOrderOn(WidgetTester tester, Finder finder, String number) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText), matchRoot: true),
  );
  _expectInOrder(paragraph.text.toPlainText(), number, paragraph.getBoxesForSelection);
}

void _expectInOrder(
  String text,
  String number,
  List<TextBox> Function(TextSelection selection) boxesFor,
) {
  final start = text.indexOf(number);
  expect(start, isNonNegative, reason: '"$text" does not contain $number');
  // The left edge of every character of the number, in the order it is read.
  final lefts = [
    for (var i = start; i < start + number.length; i++)
      boxesFor(TextSelection(baseOffset: i, extentOffset: i + 1)).single.left,
  ];
  for (var i = 1; i < lefts.length; i++) {
    expect(
      lefts[i],
      greaterThan(lefts[i - 1]),
      reason: '"${number[i]}" (character $i of $number) is drawn left of the one before it',
    );
  }
}
