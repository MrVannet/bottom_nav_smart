import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/smart_nav_config.dart';
import '../../painters/gradient_border_painter.dart';
import '../../painters/surface_painter.dart';
import '../../themes/smart_nav_palette.dart';
import '../../widgets/ambient_loop.dart';
import '../../widgets/smart_indicator.dart';
import '../smart_nav_details.dart';
import '../smart_nav_style_delegate.dart';

/// A dark surface with glowing lines.
class NeonStyle extends SmartNavStyleDelegate {
  /// Creates the style.
  const NeonStyle();

  @override
  SmartNavStyleSpec spec(SmartNavConfig config) => const SmartNavStyleSpec(
    floating: true,
    animation: SmartNavAnimation.glow,
    radius: 24,
  );

  @override
  SmartNavPalette palette(ColorScheme scheme) =>
      SmartNavPalette.of(scheme).copyWith(
        background: const Color(0xFF0A0A14),
        active: const Color(0xFF5CF2FF),
        inactive: const Color(0xFFA9AEC4),
        indicator: const Color(0xFF5CF2FF),
        onIndicator: const Color(0xFF0A0A14),
        border: const Color(0xFF5CF2FF),
        shadow: const Color(0xFF000000),
        focus: const Color(0xFFFFFFFF),
      );

  @override
  Widget background(BuildContext context, SmartNavDetails details) {
    final config = details.config.neon;
    if (details.highContrast) {
      return CustomPaint(painter: SurfacePainter.plain(details));
    }
    final first = details.palette.border;
    final second = config.secondaryColor ?? const Color(0xFFFF4FD8);
    return RepaintBoundary(
      child: AmbientLoop(
        enabled: config.animateBorder && !details.engine.reduced,
        period: config.period,
        builder: (context, turn) => CustomPaint(
          painter: SurfacePainter.plain(details),
          foregroundPainter: GradientBorderPainter(
            gradient: SweepGradient(
              colors: [first, second, first],
              transform: GradientRotation(turn * 2 * math.pi),
            ),
            width: 1.5,
            radius: details.radius,
            glow: 5 * config.glow,
          ),
        ),
      ),
    );
  }

  @override
  Widget indicator(BuildContext context, SmartNavDetails details) =>
      SmartIndicator(
        details: details,
        paint: (canvas, frame) {
          final glow = details.config.neon.glow;
          final color = details.palette.indicator;
          final rect = frame.rect.deflate(8);
          if (rect.isEmpty) return;
          final line = RRect.fromRectAndRadius(
            Rect.fromLTWH(
              rect.left + rect.width * 0.2,
              details.contentHeight - 6,
              rect.width * 0.6,
              2.5,
            ),
            const Radius.circular(2),
          );
          if (glow > 0 && !details.highContrast) {
            canvas
              ..drawRRect(
                RRect.fromRectAndRadius(rect, const Radius.circular(16)),
                Paint()
                  ..color = color.withValues(
                    alpha: (0.13 * glow * frame.opacity).clamp(0.0, 1.0),
                  ),
              )
              ..drawRRect(
                line.inflate(1.5),
                Paint()
                  ..color = color.withValues(alpha: frame.opacity)
                  ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 * glow),
              );
          }
          canvas.drawRRect(
            line,
            Paint()..color = color.withValues(alpha: frame.opacity),
          );
        },
      );
}
