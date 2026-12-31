import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/smart_nav_config.dart';
import '../../painters/surface_painter.dart';
import '../../themes/smart_nav_palette.dart';
import '../../widgets/smart_indicator.dart';
import '../smart_nav_details.dart';
import '../smart_nav_style_delegate.dart';

/// A solid capsule above the page.
class FloatingStyle extends SmartNavStyleDelegate {
  /// Creates the style.
  const FloatingStyle();

  @override
  SmartNavStyleSpec spec(SmartNavConfig config) => const SmartNavStyleSpec(
    floating: true,
    animation: SmartNavAnimation.floating,
    radius: 32,
    elevation: 12,
    iconOnIndicator: true,
    labelOnIndicator: true,
  );

  @override
  SmartNavPalette palette(ColorScheme scheme) =>
      SmartNavPalette.of(scheme).copyWith(
        background: scheme.surfaceContainerLowest,
        indicator: scheme.primaryContainer,
        onIndicator: scheme.onPrimaryContainer,
      );

  @override
  Widget background(BuildContext context, SmartNavDetails details) =>
      CustomPaint(
        painter: SurfacePainter.plain(
          details,
          border: details.palette.border.withValues(alpha: 0.4),
        ),
      );

  @override
  Widget indicator(BuildContext context, SmartNavDetails details) =>
      SmartIndicator.box(details: details, inset: 6);
}
