import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/smart_nav_config.dart';
import '../../painters/surface_painter.dart';
import '../../themes/smart_nav_palette.dart';
import '../../widgets/smart_indicator.dart';
import '../smart_nav_details.dart';
import '../smart_nav_style_delegate.dart';

/// The selected item is a wide pill with its label. The others show an icon.
class PillStyle extends SmartNavStyleDelegate {
  /// Creates the style.
  const PillStyle();

  @override
  SmartNavStyleSpec spec(SmartNavConfig config) => const SmartNavStyleSpec(
    horizontal: true,
    labelBehavior: SmartNavLabelBehavior.selectedOnly,
    iconOnIndicator: true,
    labelOnIndicator: true,
    elevation: 6,
  );

  @override
  SmartNavPalette palette(ColorScheme scheme) =>
      SmartNavPalette.of(scheme).copyWith(
        background: scheme.surfaceContainerLow,
        indicator: scheme.primary,
        onIndicator: scheme.onPrimary,
      );

  @override
  Widget background(BuildContext context, SmartNavDetails details) =>
      CustomPaint(painter: SurfacePainter.plain(details));

  @override
  Widget indicator(BuildContext context, SmartNavDetails details) =>
      SmartIndicator.box(
        details: details,
        inset: details.config.pill.inset,
        radius: details.config.pill.radius,
      );
}
