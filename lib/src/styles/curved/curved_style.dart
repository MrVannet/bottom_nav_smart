import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../models/smart_nav_config.dart';
import '../../painters/surface_painter.dart';
import '../../themes/smart_nav_palette.dart';
import '../../widgets/smart_indicator.dart';
import '../smart_nav_details.dart';
import '../smart_nav_style_delegate.dart';

/// A bar with a dip that follows the selected item, which sits in a circle.
class CurvedStyle extends SmartNavStyleDelegate {
  /// Creates the style.
  const CurvedStyle();

  @override
  SmartNavStyleSpec spec(SmartNavConfig config) => SmartNavStyleSpec(
    lift: config.curve.iconOffset,
    minHeight: 68,
    iconOnIndicator: true,
  );

  @override
  SmartNavPalette palette(ColorScheme scheme) =>
      SmartNavPalette.of(scheme)
          .copyWith(indicator: scheme.primary, onIndicator: scheme.onPrimary);

  /// The outline of the bar with a dip around [center].
  static Path outline(
    Size size,
    double radius,
    double? center,
    SmartCurveConfig c,
  ) {
    final top = Path();
    if (center == null || c.depth == 0) {
      top.addRect(Offset.zero & size);
    } else {
      final half = c.width / 2;
      top
        ..moveTo(math.min(0, center - half), 0)
        ..lineTo(center - half, 0)
        ..cubicTo(
          center - half * 0.55,
          0,
          center - half * 0.6,
          c.depth,
          center,
          c.depth,
        )
        ..cubicTo(
          center + half * 0.6,
          c.depth,
          center + half * 0.55,
          0,
          center + half,
          0,
        )
        ..lineTo(math.max(size.width, center + half), 0)
        ..lineTo(math.max(size.width, center + half), size.height)
        ..lineTo(math.min(0, center - half), size.height)
        ..close();
    }
    return Path.combine(
      PathOperation.intersect,
      top,
      Path()
        ..addRRect(BorderRadius.circular(radius).toRRect(Offset.zero & size)),
    );
  }

  @override
  Widget background(BuildContext context, SmartNavDetails details) =>
      RepaintBoundary(
        child: CustomPaint(
          painter: SurfacePainter(
            path: (size) => outline(
              size,
              details.radius,
              details.indicatorFrame?.rect.center.dx,
              details.config.curve,
            ),
            color: details.palette.background,
            border: details.highContrast ? details.palette.border : null,
            borderWidth: 2,
            shadow: details.palette.shadow,
            elevation: details.elevation,
            repaint: details.animator,
          ),
        ),
      );

  @override
  Widget indicator(BuildContext context, SmartNavDetails details) =>
      SmartIndicator(
        details: details,
        paint: (canvas, frame) {
          final center = Offset(
            frame.rect.center.dx,
            details.iconCenter - details.config.curve.iconOffset,
          );
          canvas.drawCircle(
            center,
            details.config.iconSize * 0.95,
            Paint()
              ..color = details.palette.indicator.withValues(
                alpha: frame.opacity,
              ),
          );
        },
      );
}
