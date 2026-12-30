import 'package:flutter/widgets.dart';

/// Rebuilds with a value that runs from 0 to 1 again and again.
///
/// It stops while disabled, and while the page is not visible.
class AmbientLoop extends StatefulWidget {
  /// Creates a loop.
  const AmbientLoop({
    super.key,
    required this.enabled,
    required this.period,
    required this.builder,
  });

  /// Whether it runs. The value is 0 otherwise.
  final bool enabled;

  /// The time of one round.
  final Duration period;

  /// Builds with the current value.
  final Widget Function(BuildContext context, double value) builder;

  @override
  State<AmbientLoop> createState() => _AmbientLoopState();
}

class _AmbientLoopState extends State<AmbientLoop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void initState() {
    super.initState();
    _apply();
  }

  @override
  void didUpdateWidget(AmbientLoop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.period != widget.period) {
      _apply();
    }
  }

  void _apply() {
    _loop.duration = widget.period;
    if (widget.enabled && widget.period > Duration.zero) {
      _loop.repeat();
    } else {
      _loop
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _loop,
    builder: (context, _) => widget.builder(context, _loop.value),
  );
}
