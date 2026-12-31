import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../animations/morph_animation.dart';
import '../../core/enums.dart';
import '../../models/smart_nav_config.dart';
import '../../painters/surface_painter.dart';
import '../../themes/smart_nav_palette.dart';
import '../../widgets/smart_indicator.dart';
import '../smart_nav_details.dart';
import '../smart_nav_style_delegate.dart';

/// The top edge bulges above the selected item, and the indicator changes its
/// shape from item to item.
class MorphingStyle extends SmartNavStyleDelegate {
  /// Creates the style.
  const MorphingStyle();

  @override
  SmartNavStyleSpec spec(SmartNavConfig config) => const SmartNavStyleSpec(
    animation: SmartNavAnimation.morph,
    minHeight: 68,
    iconBox: Size(52, 38),
    iconOnIndicator: true,
  );

  @override
  SmartNavPalette palette(ColorScheme scheme) =>
      SmartNavPalette.of(scheme).copyWith(
        background: scheme.surfaceContainerLow,
        indicator: scheme.tertiaryContainer,
        onIndicator: scheme.onTertiaryContainer,
        active: scheme.tertiary,
      );

  /// The outline of the bar with a bulge above [center].
  static Path outline(Size size, double radius, Rect? item, double bulge) {
    final base = Path()
      ..addRRect(BorderRadius.circular(radius).toRRect(Offset.zero & size));
    if (item == null || bulge == 0) return base;
    final half = math.max(item.width * 0.75, 40.0);
    final center = item.center.dx;
    final hill = Path()
      ..moveTo(center - half, 1)
      ..cubicTo(
        center - half * 0.5,
        1,
        center - half * 0.5,
        -bulge,
        center,
        -bulge,
      )
      ..cubicTo(
        center + half * 0.5,
        -bulge,
        center + half * 0.5,
        1,
        center + half,
        1,
      )
      ..close();
    // The hill must not stand out beside a rounded corner.
    final allowed = Path()
      ..addRect(
        Rect.fromLTRB(radius * 0.6, -bulge - 1, size.width - radius * 0.6, 2),
      );
    return Path.combine(
      PathOperation.union,
      base,
      Path.combine(PathOperation.intersect, hill, allowed),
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
              details.indicatorFrame?.rect,
              details.config.morph.bulge,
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
          final box = details.iconBox;
          final resting = details.geometry.cross;
          final scale = frame.rect.height / resting;
          canvas.drawPath(
            wavyPath(
              Rect.fromCenter(
                center: Offset(frame.rect.center.dx, details.iconCenter),
                width: math.min(box.width, frame.rect.width) * scale,
                height: box.height * scale,
              ),
              details.animator.position.value,
              details.config.morph.waviness,
            ),
            Paint()
              ..color = details.palette.indicator.withValues(
                alpha: frame.opacity,
              ),
          );
        },
      );
}
