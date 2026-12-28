import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// The bottom edge of every header: the open pages of the book in the faculty's seal.
/// Two humps meet at the spine; a light blue page, a crimson one, then the screen below.
///
/// It is the `shape` of the app bar in the theme, so every screen has it. The edge takes
/// the last [depth] pixels of the bar: a bar with something at its bottom, such as tabs,
/// leaves that much room under it.
class BookPagesBorder extends ShapeBorder {
  const BookPagesBorder();

  /// How much of the bar's bottom the pages take.
  static const double depth = 20;

  /// How strongly a page rises over the spine.
  static const double _hump = 10;

  /// The height of the pages' visible edges.
  static const double _bluePage = 4;
  static const double _crimsonPage = 3;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  /// The area above one page's edge, whose spine is [up] pixels over the bar's bottom.
  Path _above(Rect rect, double up) {
    final spine = rect.bottom - up;
    final top = spine - _hump * 1.6;
    final side = spine - _hump * .4;
    final w = rect.width;
    return Path()
      ..moveTo(rect.left, rect.top)
      ..lineTo(rect.left, side)
      ..cubicTo(rect.left + w * .13, top, rect.left + w * .38, top, rect.center.dx, spine)
      ..cubicTo(rect.right - w * .38, top, rect.right - w * .13, top, rect.right, side)
      ..lineTo(rect.right, rect.top)
      ..close();
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _above(rect, 0);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _above(rect, 0);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final edge = _above(rect, 0);
    final crimson = _above(rect, _crimsonPage);
    final blue = _above(rect, _crimsonPage + _bluePage);
    canvas
      ..drawPath(
        Path.combine(PathOperation.difference, crimson, blue),
        Paint()..color = AppColors.bookPage,
      )
      ..drawPath(
        Path.combine(PathOperation.difference, edge, crimson),
        Paint()..color = AppColors.crimson,
      );
  }

  @override
  ShapeBorder scale(double t) => this;
}
