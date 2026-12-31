import 'package:material_ui/material_ui.dart';

import '../styles/smart_nav_details.dart';

/// Paints a surface of any shape with a soft shadow, a fill and a border.
class SurfacePainter extends CustomPainter {
  /// Creates a painter. [path] is called again whenever [repaint] notifies.
  SurfacePainter({
    required this.path,
    required this.color,
    this.gradient,
    this.border,
    this.borderWidth = 0,
    this.shadow = const Color(0x00000000),
    this.elevation = 0,
    this.onlyTopBorder = false,
    super.repaint,
  });

  /// The surface of [details] with the usual rounded or square shape.
  factory SurfacePainter.plain(
    SmartNavDetails details, {
    Color? color,
    Gradient? gradient,
    Color? border,
  }) => SurfacePainter(
    path: (size) =>
        Path()..addRRect(details.borderRadius.toRRect(Offset.zero & size)),
    color: color ?? details.palette.background,
    gradient: gradient,
    border: details.highContrast ? details.palette.border : border,
    borderWidth: details.highContrast ? 2 : 1,
    shadow: details.palette.shadow,
    elevation: details.elevation,
    // The other edges of a docked bar are the edges of the screen.
    onlyTopBorder: !details.floating && !details.geometry.vertical,
  );

  /// Returns the outline for a size.
  final Path Function(Size size) path;

  /// The fill.
  final Color color;

  /// A fill instead of [color].
  final Gradient? gradient;

  /// The colour of the border.
  final Color? border;

  /// The width of the border.
  final double borderWidth;

  /// The colour of the shadow.
  final Color shadow;

  /// The strength of the shadow.
  final double elevation;

  /// Whether the border is only drawn at the top.
  final bool onlyTopBorder;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = path(size);
    paintSoftShadow(canvas, outline, shadow, elevation);
    canvas.drawPath(
      outline,
      Paint()
        ..color = color
        ..shader = gradient?.createShader(Offset.zero & size),
    );
    if (border == null || borderWidth == 0) return;
    if (onlyTopBorder) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, borderWidth),
        Paint()..color = border!,
      );
    } else {
      canvas.drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth
          ..color = border!,
      );
    }
  }

  // The outline can read anything, so a rebuilt painter always repaints.
  @override
  bool shouldRepaint(SurfacePainter oldDelegate) => true;
}

/// Paints a wide, faint shadow and a narrow one under [outline].
void paintSoftShadow(
  Canvas canvas,
  Path outline,
  Color color,
  double elevation,
) {
  if (elevation <= 0 || color.a == 0) return;
  for (final (blur, dy, alpha) in [
    (elevation * 2, elevation * 0.8, 0.12),
    (elevation * 0.4, elevation * 0.15, 0.10),
  ]) {
    canvas.drawPath(
      outline.shift(Offset(0, dy)),
      Paint()
        ..color = color.withValues(alpha: color.a * alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );
  }
}
