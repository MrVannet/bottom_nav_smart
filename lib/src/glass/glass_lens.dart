import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../styles/smart_nav_details.dart';
import '../widgets/smart_indicator.dart';
import 'glass_quality.dart';

/// The clear lens that lies over the items while the selection moves.
///
/// It bends the items and the page below its edge where Flutter can filter
/// with a shader, which needs Impeller. Elsewhere only its light shows. There
/// is nothing to draw while the selection rests.
class SmartGlassLens extends StatefulWidget {
  /// Creates a lens that follows the indicator of [details].
  const SmartGlassLens({super.key, required this.details});

  /// The navigation below the lens.
  final SmartNavDetails details;

  /// The place of the lens in [details].
  static Rect? rectOf(SmartNavDetails details) {
    final frame = details.indicatorFrame;
    return frame == null ? null : SmartIndicator.boxOf(frame.rect);
  }

  @override
  State<SmartGlassLens> createState() => _SmartGlassLensState();
}

class _SmartGlassLensState extends State<SmartGlassLens> {
  static ui.FragmentProgram? _program;
  static Future<void>? _loading;

  ui.FragmentShader? _shader;

  static Future<void> _load() async {
    // Without the assets of the package, the lens does not bend.
    try {
      _program = await ui.FragmentProgram.fromAsset(
        'packages/smart_bottom_nav/shaders/glass_lens.frag',
      );
    } on Exception {
      _program = null;
    }
  }

  @override
  void initState() {
    super.initState();
    if (ui.ImageFilter.isShaderFilterSupported) unawaited(_loading ??= _load());
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  /// The filter for a lens at [rect] in this widget.
  ui.ImageFilter? _filter(Rect rect, double grip) {
    final quality = SmartGlassQualityMonitor.instance.resolve(
      widget.details.glass.quality,
    );
    final box = context.findRenderObject();
    if (_program == null ||
        quality == SmartGlassQuality.low ||
        box is! RenderBox ||
        !box.hasSize) {
      return null;
    }
    final shader = _shader ??= _program!.fragmentShader();
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final place = box.localToGlobal(rect.topLeft) * ratio;
    final strength = grip * (0.5 + 2.5 * widget.details.glass.refraction);
    // The first two floats are the size, which the engine sets.
    shader
      ..setFloat(2, place.dx)
      ..setFloat(3, place.dy)
      ..setFloat(4, rect.width * ratio)
      ..setFloat(5, rect.height * ratio)
      ..setFloat(6, rect.shortestSide * 0.24 * ratio)
      ..setFloat(7, rect.shortestSide * 0.17 * strength * ratio)
      ..setFloat(8, 1.2 * strength * ratio);
    return ui.ImageFilter.shader(shader);
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: widget.details.animator,
      builder: (context, _) {
        final grip = widget.details.animator.grip.value;
        final rect = SmartGlassLens.rectOf(widget.details);
        if (grip == 0 || rect == null) return const SizedBox.expand();
        final filter = _filter(rect, grip);
        final light = CustomPaint(
          painter: _LensPainter(
            grip: grip,
            dark: widget.details.brightness == Brightness.dark,
          ),
          size: rect.size,
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fromRect(
              rect: rect,
              child: filter == null
                  ? light
                  : Stack(
                      clipBehavior: Clip.none,
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                            rect.shortestSide / 2,
                          ),
                          child: BackdropFilter(
                            filter: filter,
                            child: const SizedBox.expand(),
                          ),
                        ),
                        light,
                      ],
                    ),
            ),
          ],
        );
      },
    ),
  );
}

/// The light on the lens: a bright rim, a soft inner edge and a thin shadow.
class _LensPainter extends CustomPainter {
  const _LensPainter({required this.grip, required this.dark});

  final double grip;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(
      rect,
      Radius.circular(size.shortestSide / 2),
    );
    Color white(double alpha) => Colors.white.withValues(alpha: alpha * grip);
    final outline = Path()..addRRect(shape);
    // The shadow lies outside only, so that the lens stays clear.
    canvas
      ..save()
      ..clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(rect.inflate(24)),
          outline,
        ),
      )
      ..drawRRect(
        shape.shift(const Offset(0, 3)),
        Paint()
          ..color = Colors.black.withValues(alpha: (dark ? 0.4 : 0.2) * grip)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      )
      ..restore()
      ..save()
      ..clipRRect(shape)
      ..drawRRect(shape, Paint()..color = white(dark ? 0.02 : 0.08))
      ..drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = white(dark ? 0.12 : 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..restore()
      ..drawRRect(
        shape.deflate(0.6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..shader = SweepGradient(
            transform: const GradientRotation(-math.pi * 0.75),
            colors: [
              white(0.95),
              white(0.3),
              white(0.15),
              white(0.8),
              white(0.25),
              white(0.2),
              white(0.95),
            ],
          ).createShader(rect),
      );
  }

  @override
  bool shouldRepaint(_LensPainter oldDelegate) =>
      grip != oldDelegate.grip || dark != oldDelegate.dark;
}
