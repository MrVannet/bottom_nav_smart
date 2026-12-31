import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/smart_nav_config.dart';
import '../../painters/surface_painter.dart';
import '../../themes/smart_nav_palette.dart';
import '../../widgets/smart_indicator.dart';
import '../smart_nav_details.dart';
import '../smart_nav_style_delegate.dart';

/// A plain surface and box, meant to be replaced by `SmartNavBuilders`.
class CustomStyle extends SmartNavStyleDelegate {
  /// Creates the style.
  const CustomStyle();

  @override
  SmartNavStyleSpec spec(SmartNavConfig config) => const SmartNavStyleSpec(
    animation: SmartNavAnimation.slide,
    elevation: 0,
    iconOnIndicator: true,
    labelOnIndicator: true,
  );

  @override
  SmartNavPalette palette(ColorScheme scheme) => SmartNavPalette.of(scheme);

  @override
  Widget background(BuildContext context, SmartNavDetails details) =>
      CustomPaint(painter: SurfacePainter.plain(details));

  @override
  Widget indicator(BuildContext context, SmartNavDetails details) =>
      SmartIndicator.box(details: details);
}
