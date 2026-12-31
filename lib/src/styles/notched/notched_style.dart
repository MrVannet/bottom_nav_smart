import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/smart_nav_config.dart';
import '../../painters/surface_painter.dart';
import '../../themes/smart_nav_palette.dart';
import '../../widgets/smart_indicator.dart';
import '../smart_nav_details.dart';
import '../smart_nav_style_delegate.dart';

/// A bar with a notch around the centre action.
class NotchedStyle extends SmartNavStyleDelegate {
  /// Creates the style.
  const NotchedStyle();

  @override
  SmartNavStyleSpec spec(SmartNavConfig config) => const SmartNavStyleSpec(
    animation: SmartNavAnimation.scale,
    labelOnIndicator: false,
  );

  @override
  SmartNavPalette palette(ColorScheme scheme) =>
      SmartNavPalette.of(scheme)
          .copyWith(background: scheme.surfaceContainerLow);

  /// The outline of the bar, cut around the action.
  static Path outline(Size size, SmartNavDetails details) {
    final host = Offset.zero & size;
    final notch = details.config.notch;
    final center = details.actionCenter;
    return Path.combine(
      PathOperation.intersect,
      notch.shape.getOuterPath(
        host,
        center == null
            ? null
            : Rect.fromCircle(
                center: center,
                radius: notch.actionSize / 2 + notch.margin,
              ),
      ),
      Path()..addRRect(details.borderRadius.toRRect(host)),
    );
  }

  @override
  Widget background(BuildContext context, SmartNavDetails details) =>
      CustomPaint(
        painter: SurfacePainter(
          path: (size) => outline(size, details),
          color: details.palette.background,
          border: details.highContrast ? details.palette.border : null,
          borderWidth: 2,
          shadow: details.palette.shadow,
          elevation: details.elevation,
        ),
      );

  @override
  Widget indicator(BuildContext context, SmartNavDetails details) =>
      SmartIndicator(
        details: details,
        paint: (canvas, frame) => canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(frame.rect.center.dx, details.contentHeight - 5),
              width: 20 * frame.opacity,
              height: 3,
            ),
            const Radius.circular(2),
          ),
          Paint()
            ..color = details.palette.active.withValues(alpha: frame.opacity),
        ),
      );
}
