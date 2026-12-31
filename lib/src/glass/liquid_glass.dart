import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../models/smart_glass_config.dart';
import '../painters/surface_painter.dart';
import 'glass_painter.dart';
import 'glass_quality.dart';

/// A piece of glass that blurs the page behind it.
///
/// It is drawn by Flutter and only looks similar to the glass of recent iOS
/// versions. The page behind is blurred but not bent.
class SmartLiquidGlass extends StatefulWidget {
  /// Creates a piece of glass.
  const SmartLiquidGlass({
    super.key,
    this.config = const SmartGlassConfig(),
    this.borderRadius,
    this.elevation = 8,
    this.brightness,
    this.light,
    this.lightListenable,
    this.child,
  });

  /// The look of the glass.
  final SmartGlassConfig config;

  /// The corner radius. Defaults to the one of [config].
  final double? borderRadius;

  /// The strength of the shadow.
  final double elevation;

  /// Whether the glass is light or dark. Defaults to the theme.
  final Brightness? brightness;

  /// Returns the place of the light, from 0 to 1 in both directions.
  final Offset Function(Size size)? light;

  /// Redraws the light when it notifies.
  final Listenable? lightListenable;

  /// What is on the glass.
  final Widget? child;

  static ui.FragmentProgram? _program;
  static Future<void>? _loading;

  /// Loads the shader of [SmartGlassQuality.high] early. Optional: without it,
  /// the first glass of that quality uses gradients until the shader is ready.
  static Future<void> precache() => _loading ??= () async {
    // An app or a test may run without the assets of the package. Gradients
    // are used then.
    try {
      _program = await ui.FragmentProgram.fromAsset(
        'packages/smart_bottom_nav/shaders/liquid_glass.frag',
      );
    } on Exception {
      _program = null;
    }
  }();

  @override
  State<SmartLiquidGlass> createState() => _SmartLiquidGlassState();
}

class _SmartLiquidGlassState extends State<SmartLiquidGlass> {
  final _monitor = SmartGlassQualityMonitor.instance;

  @override
  void initState() {
    super.initState();
    _monitor
      ..attach()
      ..addListener(_rebuild);
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _monitor
      ..removeListener(_rebuild)
      ..detach();
    super.dispose();
  }

  Future<void> _load() async {
    await SmartLiquidGlass.precache();
    _rebuild();
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final theme = Theme.of(context);
    final brightness = widget.brightness ?? theme.brightness;
    final quality = _monitor.resolve(
      config.quality,
      highContrast: MediaQuery.highContrastOf(context),
    );
    if (quality == SmartGlassQuality.high &&
        SmartLiquidGlass._program == null &&
        SmartLiquidGlass._loading == null) {
      unawaited(_load());
    }
    final radius = widget.borderRadius ?? config.borderRadius;
    final tint =
        config.tint ??
        (brightness == Brightness.dark
            ? const Color(0xFF16161C)
            : const Color(0xFFFFFFFF));
    final blurred = quality != SmartGlassQuality.low && config.blur > 0;
    final Widget surface = CustomPaint(
      painter: _TintPainter(
        // Without blur the page would shine through and disturb the labels.
        tint.withValues(alpha: blurred ? config.effectiveOpacity : 0.94),
      ),
      foregroundPainter: MediaQuery.highContrastOf(context)
          ? null
          : GlassPainter(
              config: config,
              radius: radius,
              brightness: brightness,
              light: widget.light ?? (_) => const Offset(0.2, 0),
              program: quality == SmartGlassQuality.high
                  ? SmartLiquidGlass._program
                  : null,
              repaint: widget.lightListenable,
            ),
      child: widget.child ?? const SizedBox.expand(),
    );
    return CustomPaint(
      painter: _ShadowPainter(
        radius,
        widget.elevation,
        theme.colorScheme.shadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: blurred
            ? BackdropFilter(
                filter: ui.ImageFilter.blur(
                  sigmaX: config.blur,
                  sigmaY: config.blur,
                ),
                child: surface,
              )
            : surface,
      ),
    );
  }
}

class _TintPainter extends CustomPainter {
  const _TintPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawRect(Offset.zero & size, Paint()..color = color);

  @override
  bool shouldRepaint(_TintPainter oldDelegate) => color != oldDelegate.color;
}

/// The shadow is cut out below the glass. Otherwise it would darken it.
class _ShadowPainter extends CustomPainter {
  const _ShadowPainter(this.radius, this.elevation, this.color);

  final double radius;
  final double elevation;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (elevation <= 0) return;
    final rect = Offset.zero & size;
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    canvas
      ..save()
      ..clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(rect.inflate(elevation * 6)),
          outline,
        ),
      );
    paintSoftShadow(canvas, outline, color, elevation);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShadowPainter oldDelegate) =>
      radius != oldDelegate.radius ||
      elevation != oldDelegate.elevation ||
      color != oldDelegate.color;
}
