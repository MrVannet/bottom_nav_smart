import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/smart_nav_config.dart';
import '../../painters/surface_painter.dart';
import '../../themes/smart_nav_palette.dart';
import '../../widgets/smart_indicator.dart';
import '../smart_nav_details.dart';
import '../smart_nav_style_delegate.dart';

/// A dark capsule. `SmartIslandBody` opens and closes it.
class DynamicIslandStyle extends SmartNavStyleDelegate {
  /// Creates the style.
  const DynamicIslandStyle();

  @override
  SmartNavStyleSpec spec(SmartNavConfig config) => const SmartNavStyleSpec(
    floating: true,
    labelBehavior: SmartNavLabelBehavior.never,
    animation: SmartNavAnimation.elastic,
    radius: 30,
    elevation: 14,
    iconOnIndicator: true,
    labelOnIndicator: true,
  );

  @override
  SmartNavPalette palette(ColorScheme scheme) {
    final dark = scheme.brightness == Brightness.dark;
    return SmartNavPalette.of(scheme).copyWith(
      background: dark ? const Color(0xFF26262B) : const Color(0xFF0B0B0D),
      active: const Color(0xFFFFFFFF),
      inactive: const Color(0xFFC4C4CC),
      indicator: const Color(0xFF45454D),
      onIndicator: const Color(0xFFFFFFFF),
      border: const Color(0xFF3A3A42),
      focus: const Color(0xFFFFFFFF),
    );
  }

  @override
  Widget background(BuildContext context, SmartNavDetails details) =>
      CustomPaint(
        painter: SurfacePainter.plain(
          details,
          border: details.palette.border.withValues(alpha: 0.6),
        ),
      );

  @override
  Widget indicator(BuildContext context, SmartNavDetails details) =>
      SmartIndicator.box(details: details, inset: 7);
}
