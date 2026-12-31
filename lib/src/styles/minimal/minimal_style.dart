import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/smart_nav_config.dart';
import '../../painters/surface_painter.dart';
import '../../themes/smart_nav_palette.dart';
import '../../widgets/smart_indicator.dart';
import '../smart_nav_details.dart';
import '../smart_nav_style_delegate.dart';

/// Icons and labels with a dot or line under the selected one.
class MinimalStyle extends SmartNavStyleDelegate {
  /// Creates the style.
  const MinimalStyle();

  @override
  SmartNavStyleSpec spec(SmartNavConfig config) => const SmartNavStyleSpec(
    animation: SmartNavAnimation.slide,
    minHeight: 60,
    radius: 20,
    elevation: 0,
  );

  @override
  SmartNavPalette palette(ColorScheme scheme) =>
      SmartNavPalette.of(scheme)
          .copyWith(background: scheme.surface, active: scheme.onSurface);

  @override
  Widget background(BuildContext context, SmartNavDetails details) =>
      CustomPaint(
        painter: SurfacePainter.plain(details, border: details.palette.border),
      );

  @override
  Widget? indicator(BuildContext context, SmartNavDetails details) {
    final config = details.config.minimal;
    if (config.indicator == SmartMinimalIndicator.none) return null;
    final isDot = config.indicator == SmartMinimalIndicator.dot;
    final height = isDot ? config.size : config.size / 2;
    return SmartIndicator(
      details: details,
      paint: (canvas, frame) => canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(
              frame.rect.center.dx,
              details.contentHeight - 3 - height / 2,
            ),
            width: isDot ? config.size : frame.rect.width * 0.45,
            height: height,
          ),
          Radius.circular(height),
        ),
        Paint()
          ..color = details.palette.active.withValues(alpha: frame.opacity),
      ),
    );
  }
}
