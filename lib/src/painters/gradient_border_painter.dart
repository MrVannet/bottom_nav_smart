import 'package:flutter/widgets.dart';

/// Paints a rounded border with a gradient and, optionally, a glow.
class GradientBorderPainter extends CustomPainter {
  /// Creates a painter.
  const GradientBorderPainter({
    required this.gradient,
    required this.width,
    required this.radius,
    this.glow = 0,
  });

  /// The colours.
  final Gradient gradient;

  /// The width of the line.
  final double width;

  /// The corner radius.
  final double radius;

  /// The blur of a second, wider line below the border.
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(
      rect.deflate(width / 2),
      Radius.circular(radius),
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..shader = gradient.createShader(rect);
    if (glow > 0) {
      canvas.drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width * 2.5
          ..shader = line.shader
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, glow),
      );
    }
    canvas.drawRRect(shape, line);
  }

  @override
  bool shouldRepaint(GradientBorderPainter oldDelegate) =>
      gradient != oldDelegate.gradient ||
      width != oldDelegate.width ||
      radius != oldDelegate.radius ||
      glow != oldDelegate.glow;
}
