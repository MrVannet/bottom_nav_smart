import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/smart_nav_config.dart';
import '../../painters/surface_painter.dart';
import '../../themes/smart_nav_palette.dart';
import '../../widgets/smart_indicator.dart';
import '../smart_nav_details.dart';
import '../smart_nav_style_delegate.dart';

/// A shop bar with a raised cart button.
class EcommerceStyle extends SmartNavStyleDelegate {
  /// Creates the style.
  const EcommerceStyle();

  @override
  SmartNavStyleSpec spec(SmartNavConfig config) => SmartNavStyleSpec(
    animation: SmartNavAnimation.bounce,
    elevation: 10,
    raisedId: config.ecommerce.cartItemId,
    raisedSize: config.ecommerce.cartSize,
  );

  @override
  SmartNavPalette palette(ColorScheme scheme) =>
      SmartNavPalette.of(scheme).copyWith(
        background: scheme.surfaceContainerLowest,
        indicator: scheme.primary,
        onIndicator: scheme.onPrimary,
      );

  @override
  Widget background(BuildContext context, SmartNavDetails details) =>
      CustomPaint(painter: SurfacePainter.plain(details));

  @override
  Widget indicator(BuildContext context, SmartNavDetails details) =>
      SmartIndicator(
        details: details,
        paint: (canvas, frame) => canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromCenter(
              center: Offset(frame.rect.center.dx, 2),
              width: 28,
              height: 4,
            ),
            bottomLeft: const Radius.circular(4),
            bottomRight: const Radius.circular(4),
          ),
          Paint()
            ..color = details.palette.active.withValues(alpha: frame.opacity),
        ),
      );
}
