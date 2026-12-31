import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/smart_nav_item.dart';

/// The button in the middle of the bar.
class SmartCenterAction extends StatelessWidget {
  /// Creates a button.
  const SmartCenterAction({
    super.key,
    required this.action,
    required this.size,
    required this.shape,
    this.still = false,
  });

  /// What it does.
  final SmartNavAction action;

  /// The width and height.
  final double size;

  /// The shape.
  final ShapeBorder shape;

  /// Whether to skip the animations.
  final bool still;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = action.onPressed != null;
    final fill = action.backgroundColor ?? scheme.primary;
    final front = action.foregroundColor ?? scheme.onPrimary;
    final Widget button = Material(
      color: enabled ? fill : Color.lerp(fill, scheme.surface, 0.6),
      shape: shape,
      elevation: enabled ? 4 : 0,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: action.onPressed,
        customBorder: shape,
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: AnimatedRotation(
              turns: action.active ? 0.125 : 0,
              duration: still
                  ? Duration.zero
                  : const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              child: IconTheme.merge(
                data: IconThemeData(color: front, size: math.max(20, size / 2)),
                child: action.child ?? Icon(action.icon),
              ),
            ),
          ),
        ),
      ),
    );
    final labelled = Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      enabled: enabled,
      label: action.label,
      onTap: action.onPressed,
      child: button,
    );
    final result = Overlay.maybeOf(context) == null
        ? labelled
        : Tooltip(
            message: action.label,
            excludeFromSemantics: true,
            preferBelow: false,
            child: labelled,
          );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0.4, end: 1),
      duration: still ? Duration.zero : const Duration(milliseconds: 360),
      curve: Curves.easeOutBack,
      builder: (context, value, child) =>
          Transform.scale(scale: value, child: child),
      child: result,
    );
  }
}
