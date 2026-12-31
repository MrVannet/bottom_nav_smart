import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/smart_nav_config.dart';
import '../../painters/surface_painter.dart';
import '../../themes/smart_nav_palette.dart';
import '../../widgets/smart_indicator.dart';
import '../smart_nav_details.dart';
import '../smart_nav_style_delegate.dart';

/// The look of Material 3 navigation bars.
class MaterialStyle extends SmartNavStyleDelegate {
  /// Creates the style.
  const MaterialStyle();

  @override
  SmartNavStyleSpec spec(SmartNavConfig config) => const SmartNavStyleSpec(
    animation: SmartNavAnimation.slide,
    minHeight: 72,
    elevation: 0,
    iconBox: Size(60, 32),
    iconOnIndicator: true,
    ripple: true,
  );

  @override
  SmartNavPalette palette(ColorScheme scheme) =>
      SmartNavPalette.of(scheme).copyWith(active: scheme.onSurface);

  @override
  Widget background(BuildContext context, SmartNavDetails details) =>
      CustomPaint(painter: SurfacePainter.plain(details));

  @override
  Widget indicator(BuildContext context, SmartNavDetails details) =>
      SmartIndicator(
        details: details,
        paint: (canvas, frame) {
          final box = details.iconBox;
          // Effects that change the size of the item change the pill too.
          final resting = details.geometry.cross;
          final height = box.height * (frame.rect.height / resting);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(frame.rect.center.dx, details.iconCenter),
                width: box.width.clamp(0, frame.rect.width),
                height: height,
              ),
              Radius.circular(height / 2),
            ),
            Paint()
              ..color = details.palette.indicator.withValues(
                alpha: details.palette.indicator.a * frame.opacity,
              ),
          );
        },
      );
}
