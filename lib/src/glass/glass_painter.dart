import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../models/smart_glass_config.dart';

/// Paints the light on the glass: highlight, edge reflection and the coloured
/// bands that imitate refraction.
class GlassPainter extends CustomPainter {
  /// Creates a painter. [light] returns the place of the light, from 0 to 1.
  GlassPainter({
    required this.config,
    required this.radius,
    required this.brightness,
    required this.light,
    this.program,
    super.repaint,
  });

  /// The strengths.
  final SmartGlassConfig config;

  /// The corner radius.
  final double radius;

  /// Light is weaker on dark glass.
  final Brightness brightness;

  /// The place of the light, from 0 to 1 in both directions.
  final Offset Function(Size size) light;

  /// The compiled shader. Without it, gradients are used.
  final ui.FragmentProgram? program;

  // Kept between frames: creating a shader for every frame is wasteful.
  late final ui.FragmentShader? _shader = program?.fragmentShader();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final spot = light(size);
    final strength = brightness == Brightness.dark ? 0.5 : 1.0;
    if (_shader case final shader?) {
      shader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, radius)
        ..setFloat(3, spot.dx)
        ..setFloat(4, spot.dy)
        ..setFloat(5, config.highlightIntensity * strength)
        ..setFloat(6, config.reflection)
        ..setFloat(7, config.refraction);
      canvas.drawRect(rect, Paint()..shader = shader);
    } else {
      _paintSpot(canvas, shape, spot, strength);
      _paintBands(canvas, shape);
    }
    _paintEdge(canvas, shape, spot);
  }

  void _paintSpot(Canvas canvas, RRect shape, Offset spot, double strength) {
    if (config.highlightIntensity == 0) return;
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(spot.dx * 2 - 1, spot.dy * 2 - 1),
          radius: 1.6,
          colors: [
            Colors.white.withValues(
              alpha: config.highlightIntensity * 0.4 * strength,
            ),
            const Color(0x00FFFFFF),
          ],
        ).createShader(shape.outerRect),
    );
  }

  void _paintBands(Canvas canvas, RRect shape) {
    if (config.refraction == 0) return;
    for (final (inset, color) in const [
      (2.0, Color(0xFFFF6B8B)),
      (3.5, Color(0xFF6BFFD0)),
      (5.0, Color(0xFF6BA8FF)),
    ]) {
      canvas.drawRRect(
        shape.deflate(inset),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = color.withValues(alpha: config.refraction * 0.3),
      );
    }
  }

  void _paintEdge(Canvas canvas, RRect shape, Offset spot) {
    if (config.borderWidth == 0) return;
    final bright = (0.35 + config.reflection).clamp(0.0, 1.0);
    canvas.drawRRect(
      shape.deflate(config.borderWidth / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = config.borderWidth
        ..shader = LinearGradient(
          begin: Alignment(spot.dx * 2 - 1, -1),
          end: Alignment(1 - spot.dx * 2, 1),
          colors: [
            Colors.white.withValues(alpha: bright),
            Colors.white.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: bright * 0.6),
          ],
        ).createShader(shape.outerRect),
    );
  }

  @override
  bool shouldRepaint(GlassPainter oldDelegate) => true;

  @override
  bool hitTest(Offset position) => false;
}
