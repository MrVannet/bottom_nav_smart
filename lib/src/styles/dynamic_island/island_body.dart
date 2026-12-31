import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../models/smart_nav_item.dart';
import '../../widgets/smart_badge.dart';
import '../smart_nav_details.dart';

/// The dynamic island: a small capsule with the current item, which opens into
/// all items and the actions for the current item.
///
/// It opens on a tap or a swipe up. It closes on a tap on the selected item or
/// a swipe down.
class SmartIslandBody extends StatefulWidget {
  /// Creates the island. [details] describe the open state without actions.
  const SmartIslandBody({
    super.key,
    required this.details,
    required this.background,
    required this.indicator,
    required this.items,
    required this.actions,
    required this.labelStyle,
    required this.maxTextScale,
    required this.expanded,
    required this.onExpand,
    required this.onCollapse,
  });

  /// The open state.
  final SmartNavDetails details;

  /// The surface. It takes any size.
  final Widget background;

  /// The mark of the selected item.
  final Widget? indicator;

  /// The row of items.
  final Widget items;

  /// The extra actions.
  final List<SmartNavAction> actions;

  /// The style of the labels.
  final TextStyle labelStyle;

  /// The largest text scale.
  final double maxTextScale;

  /// Whether it is open.
  final bool expanded;

  /// Asks to open it.
  final VoidCallback onExpand;

  /// Asks to close it.
  final VoidCallback onCollapse;

  @override
  State<SmartIslandBody> createState() => _SmartIslandBodyState();
}

class _SmartIslandBodyState extends State<SmartIslandBody>
    with SingleTickerProviderStateMixin {
  static const _actionsHeight = 56.0;

  double _swiped = 0;

  late final AnimationController _open = AnimationController(
    vsync: this,
    value: widget.expanded ? 1 : 0,
  );

  @override
  void didUpdateWidget(SmartIslandBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded != widget.expanded) {
      widget.details.engine.driveItem(_open, widget.expanded);
    }
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final details = widget.details;
    final engine = details.engine;
    final item = details.selectedIndex < 0
        ? details.items.first
        : details.items[details.selectedIndex];
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: widget.maxTextScale);
    final painter = TextPainter(
      text: TextSpan(
        text: item.label,
        style: DefaultTextStyle.of(context).style.merge(widget.labelStyle),
      ),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final open = details.size;
    final closed = Size(
      math.min(
        open.width,
        math.max(120, painter.width + details.config.iconSize + 48),
      ),
      math.max(48, painter.height + 20),
    );
    painter.dispose();

    return TweenAnimationBuilder<double>(
      tween: Tween(end: widget.actions.isEmpty ? 0 : _actionsHeight),
      duration: engine.isStill ? Duration.zero : engine.motion.duration,
      curve: engine.motion.curve,
      builder: (context, actionsHeight, _) => AnimatedBuilder(
        animation: _open,
        builder: (context, _) {
          final t = _open.value.clamp(0.0, 1.0);
          final full = Size(open.width, open.height + actionsHeight);
          final size = Size.lerp(closed, full, t)!;
          return GestureDetector(
            onVerticalDragStart: (_) => _swiped = 0,
            onVerticalDragUpdate: (drag) => _swiped += drag.delta.dy,
            onVerticalDragEnd: (_) {
              if (_swiped > 12) widget.onCollapse();
              if (_swiped < -12) widget.onExpand();
            },
            child: SizedBox.fromSize(
              size: size,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: widget.background),
                  if (t > 0)
                    Positioned.fill(
                      child: _layer(
                        shown: widget.expanded,
                        opacity: ((t - 0.35) / 0.65).clamp(0.0, 1.0),
                        child: _clip(full, _opened(full, actionsHeight, t)),
                      ),
                    ),
                  if (t < 1)
                    Positioned.fill(
                      child: _layer(
                        shown: !widget.expanded,
                        opacity: (1 - t / 0.4).clamp(0.0, 1.0),
                        child: _closed(context, item, scaler),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _layer({
    required bool shown,
    required double opacity,
    required Widget child,
  }) => ExcludeFocus(
    excluding: !shown,
    child: ExcludeSemantics(
      excluding: !shown,
      child: IgnorePointer(
        ignoring: !shown,
        child: Opacity(opacity: opacity, child: child),
      ),
    ),
  );

  Widget _clip(Size size, Widget child) => ClipRRect(
    borderRadius: widget.details.borderRadius,
    child: OverflowBox(
      alignment: Alignment.bottomCenter,
      minWidth: size.width,
      maxWidth: size.width,
      minHeight: size.height,
      maxHeight: size.height,
      child: child,
    ),
  );

  Widget _opened(Size size, double actionsHeight, double t) => Stack(
    children: [
      if (actionsHeight > 0)
        Positioned(
          left: 0,
          right: 0,
          top: actionsHeight - _actionsHeight,
          height: _actionsHeight,
          child: _actionRow(t),
        ),
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        height: widget.details.size.height,
        child: Stack(
          children: [
            if (widget.indicator != null)
              Positioned.fill(child: widget.indicator!),
            Positioned.fill(child: widget.items),
          ],
        ),
      ),
    ],
  );

  Widget _actionRow(double t) {
    final palette = widget.details.palette;
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Row(
          children: [
            for (final (i, action) in widget.actions.indexed)
              () {
                // One after the other.
                final own = ((t - 0.4 - i * 0.1) / 0.3).clamp(0.0, 1.0);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Transform.translate(
                    offset: Offset(0, 14 * (1 - own)),
                    child: Opacity(
                      opacity: own,
                      child: TextButton.icon(
                        onPressed: action.onPressed,
                        style: TextButton.styleFrom(
                          foregroundColor:
                              action.foregroundColor ?? palette.onIndicator,
                          backgroundColor:
                              action.backgroundColor ??
                              palette.indicator.withValues(alpha: 0.6),
                          minimumSize: const Size(48, 40),
                        ),
                        icon: action.child ?? Icon(action.icon, size: 18),
                        label: Text(
                          action.label,
                          textScaler: MediaQuery.textScalerOf(context)
                              .clamp(maxScaleFactor: 1.3),
                        ),
                      ),
                    ),
                  ),
                );
              }(),
          ],
        ),
      ),
    );
  }

  Widget _closed(BuildContext context, SmartNavItem item, TextScaler scaler) {
    final palette = widget.details.palette;
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      expanded: false,
      label: item.semanticLabel ?? item.label,
      onTap: widget.onExpand,
      child: InkWell(
        onTap: widget.onExpand,
        borderRadius: widget.details.borderRadius,
        focusColor: palette.active.withValues(alpha: 0.2),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SmartBadge(
                config: item.effectiveBadge,
                backgroundColor: palette.badge,
                foregroundColor: palette.onBadge,
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: palette.active,
                    size: widget.details.config.iconSize,
                  ),
                  child:
                      item.activeIconWidget ??
                      item.iconWidget ??
                      Icon(item.activeIcon ?? item.icon),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: scaler,
                  style: widget.labelStyle.copyWith(color: palette.active),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
