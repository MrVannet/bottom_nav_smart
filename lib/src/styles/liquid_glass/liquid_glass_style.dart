import 'package:flutter/material.dart';

import '../../core/enums.dart';
import '../../glass/liquid_glass.dart';
import '../../models/smart_nav_config.dart';
import '../../painters/surface_painter.dart';
import '../../themes/smart_nav_palette.dart';
import '../../widgets/smart_indicator.dart';
import '../smart_nav_details.dart';
import '../smart_nav_style_delegate.dart';

/// Blurred, tinted glass with a brighter piece of glass on the selected item.
class LiquidGlassStyle extends SmartNavStyleDelegate {
  /// Creates the style.
  const LiquidGlassStyle();

  @override
  SmartNavStyleSpec spec(SmartNavConfig config) => const SmartNavStyleSpec(
    floating: true,
    animation: SmartNavAnimation.liquid,
    radius: 32,
    iconOnIndicator: true,
    labelOnIndicator: true,
  );

  @override
  SmartNavPalette palette(ColorScheme scheme) {
    final dark = scheme.brightness == Brightness.dark;
    return SmartNavPalette.of(scheme).copyWith(
      background: dark ? const Color(0xFF16161C) : const Color(0xFFFFFFFF),
      active: scheme.primary,
      inactive: scheme.onSurface,
      indicator: dark
          ? const Color(0x2EFFFFFF)
          : Color.lerp(
              const Color(0xFFFFFFFF),
              scheme.primary,
              0.16,
            )!.withValues(alpha: 0.75),
      onIndicator: dark ? const Color(0xFFFFFFFF) : scheme.primary,
    );
  }

  @override
  Widget background(BuildContext context, SmartNavDetails details) {
    if (details.highContrast) {
      return CustomPaint(painter: SurfacePainter.plain(details));
    }
    final config = details.glass;
    return SmartLiquidGlass(
      config: config.tint == null
          ? config.copyWith(tint: details.palette.background)
          : config,
      borderRadius: details.radius,
      elevation: details.elevation,
      brightness: details.brightness,
      lightListenable: config.dynamicLighting ? details.animator : null,
      light: (size) {
        final frame = config.dynamicLighting ? details.indicatorFrame : null;
        return frame == null
            ? const Offset(0.2, 0)
            : Offset(frame.rect.center.dx / size.width, 0);
      },
    );
  }

  @override
  Widget indicator(BuildContext context, SmartNavDetails details) =>
      SmartIndicator.box(
        details: details,
        border: details.highContrast
            ? null
            : Border.all(color: const Color(0x59FFFFFF)),
      );
}
