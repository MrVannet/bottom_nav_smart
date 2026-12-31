import 'package:flutter/widgets.dart';

import '../animations/smart_animation_engine.dart';
import '../styles/smart_nav_details.dart';

/// Paints an indicator that follows the selection without rebuilding widgets.
class SmartIndicator extends StatelessWidget {
  /// Creates an indicator that [paint] draws.
  const SmartIndicator({super.key, required this.details, required this.paint});

  /// A rounded box, [inset] smaller than the item.
  SmartIndicator.box({
    super.key,
    required this.details,
    double inset = 5,
    double? radius,
    Color? color,
    Gradient? gradient,
    BoxBorder? border,
  }) : paint = _box(details, inset, radius, color, gradient, border);

  /// The navigation to follow.
  final SmartNavDetails details;

  /// Draws the indicator.
  final void Function(Canvas canvas, SmartIndicatorFrame frame) paint;

  static void Function(Canvas, SmartIndicatorFrame) _box(
    SmartNavDetails details,
    double inset,
    double? radius,
    Color? color,
    Gradient? gradient,
    BoxBorder? border,
  ) => (canvas, frame) {
    final rect = boxOf(frame.rect, inset);
    if (rect.isEmpty || frame.opacity <= 0) return;
    final corners = Radius.circular(
      (radius ?? details.radius - inset).clamp(8, rect.shortestSide / 2 + 8),
    );
    final fill = color ?? details.palette.indicator;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, corners),
      Paint()
        ..color = fill.withValues(alpha: fill.a * frame.opacity)
        ..shader = gradient?.createShader(rect),
    );
    border?.paint(canvas, rect, borderRadius: BorderRadius.all(corners));
  };

  /// The box of [SmartIndicator.box] for an indicator at [rect].
  static Rect boxOf(Rect rect, [double by = 5]) =>
      rect.width > by * 2 && rect.height > by * 2 ? rect.deflate(by) : rect;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _IndicatorPainter(details, paint),
    ),
  );
}

class _IndicatorPainter extends CustomPainter {
  _IndicatorPainter(this.details, this.draw) : super(repaint: details.animator);

  final SmartNavDetails details;
  final void Function(Canvas canvas, SmartIndicatorFrame frame) draw;

  @override
  void paint(Canvas canvas, Size size) {
    if (details.indicatorFrame case final frame?) draw(canvas, frame);
  }

  @override
  bool shouldRepaint(_IndicatorPainter oldDelegate) => true;

  @override
  bool hitTest(Offset position) => false;
}
