import 'package:material_ui/material_ui.dart';

import '../builders/smart_nav_builders.dart';
import '../core/enums.dart';
import '../models/smart_nav_item.dart';
import '../styles/smart_nav_details.dart';
import 'smart_badge.dart';

/// How the parts of an item are placed.
@immutable
class SmartItemLayout {
  /// Creates a layout.
  const SmartItemLayout({
    required this.labelBehavior,
    required this.iconBox,
    required this.labelMaxWidth,
    required this.labelStyle,
    required this.activeLabelStyle,
    required this.maxTextScale,
    this.horizontal = false,
    this.alignStart = false,
    this.iconOnIndicator = false,
    this.labelOnIndicator = false,
    this.lift = 0,
    this.raisedSize = 0,
    this.ripple = false,
  });

  /// The distance between icon and label.
  static const gap = 3.0;

  /// The distance between icon and label next to each other.
  static const horizontalGap = 8.0;

  /// When the label shows.
  final SmartNavLabelBehavior labelBehavior;

  /// The room for the icon.
  final Size iconBox;

  /// The room for the label.
  final double labelMaxWidth;

  /// The style of the label.
  final TextStyle labelStyle;

  /// The style of the selected label.
  final TextStyle activeLabelStyle;

  /// The largest text scale.
  final double maxTextScale;

  /// Whether the label is next to the icon.
  final bool horizontal;

  /// Whether icon and label start at the edge instead of being centred.
  final bool alignStart;

  /// Whether the selected icon has the colour for the indicator.
  final bool iconOnIndicator;

  /// Whether the selected label has the colour for the indicator.
  final bool labelOnIndicator;

  /// How far the selected icon rises.
  final double lift;

  /// The size of a raised button, or 0 for a normal item.
  final double raisedSize;

  /// Whether taps show a Material ripple.
  final bool ripple;
}

/// One item of a navigation widget.
class SmartNavigationItem extends StatefulWidget {
  /// Creates an item.
  const SmartNavigationItem({
    super.key,
    required this.item,
    required this.index,
    required this.details,
    required this.layout,
    required this.onTap,
    this.focusNode,
    this.builders = const SmartNavBuilders(),
  });

  /// What to show.
  final SmartNavItem item;

  /// The position among the items that show.
  final int index;

  /// The navigation around the item.
  final SmartNavDetails details;

  /// The placement of the parts.
  final SmartItemLayout layout;

  /// Called on a tap.
  final VoidCallback onTap;

  /// The keyboard focus.
  final FocusNode? focusNode;

  /// Replacements for parts of the item.
  final SmartNavBuilders builders;

  @override
  State<SmartNavigationItem> createState() => _SmartNavigationItemState();
}

class _SmartNavigationItemState extends State<SmartNavigationItem> {
  bool _focused = false;
  bool _pressed = false;

  SmartNavItem get item => widget.item;
  SmartNavDetails get details => widget.details;
  SmartItemLayout get layout => widget.layout;
  bool get selected => widget.index == details.selectedIndex;

  @override
  Widget build(BuildContext context) {
    final icon = _icon(context);
    final label = _label();
    final builder = item.builder ?? widget.builders.item;
    final inside = builder != null
        ? builder(
            context,
            SmartNavItemDetails(
              item: item,
              selected: selected,
              progress: details.animator.progress(item.id),
              icon: icon,
              label: label,
              navigation: details,
            ),
          )
        : _arrange(icon, label);
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      selected: selected,
      enabled: item.enabled,
      focusable: item.enabled,
      focused: item.enabled ? _focused : null,
      label: _semanticLabel(context),
      onTap: item.enabled ? widget.onTap : null,
      onLongPress: item.enabled ? item.onLongPress : null,
      child: _tooltip(context, _tappable(inside)),
    );
  }

  String _semanticLabel(BuildContext context) {
    final badge = item.effectiveBadge;
    final position = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    )?.tabLabel(tabIndex: widget.index + 1, tabCount: details.items.length);
    return [
      [
        item.semanticLabel ?? item.label,
        if (badge.isShown) ?badge.effectiveSemanticLabel,
      ].join(', '),
      ?position,
    ].join('\n');
  }

  Widget _tooltip(BuildContext context, Widget child) {
    final message =
        item.tooltip ??
        (layout.labelBehavior == SmartNavLabelBehavior.always
            ? null
            : item.label);
    if (message == null ||
        message.isEmpty ||
        Overlay.maybeOf(context) == null) {
      return child;
    }
    return Tooltip(
      message: message,
      excludeFromSemantics: true,
      preferBelow: false,
      triggerMode: item.onLongPress == null
          ? TooltipTriggerMode.longPress
          : TooltipTriggerMode.manual,
      child: child,
    );
  }

  Widget _tappable(Widget child) {
    final color = details.palette.inactive;
    final showFocus =
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return InkWell(
      onTap: item.enabled ? widget.onTap : null,
      onLongPress: item.enabled ? item.onLongPress : null,
      focusNode: widget.focusNode,
      canRequestFocus: item.enabled,
      mouseCursor: item.enabled ? null : SystemMouseCursors.basic,
      onFocusChange: (value) => setState(() => _focused = value),
      onHighlightChanged: (value) => setState(() => _pressed = value),
      borderRadius: BorderRadius.circular(16),
      splashFactory: layout.ripple ? null : NoSplash.splashFactory,
      splashColor: layout.ripple ? color.withValues(alpha: 0.12) : null,
      highlightColor: Colors.transparent,
      focusColor: Colors.transparent,
      hoverColor: color.withValues(alpha: 0.05),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: showFocus
              ? Border.all(color: details.palette.focus, width: 2)
              : null,
        ),
        child: details.engine.isStill
            ? child
            : AnimatedScale(
                scale: _pressed ? 0.94 : 1,
                duration: const Duration(milliseconds: 110),
                child: child,
              ),
      ),
    );
  }

  Widget _arrange(Widget icon, Widget label) {
    if (layout.raisedSize > 0) {
      return Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          icon,
          if (layout.labelBehavior != SmartNavLabelBehavior.never)
            Positioned(
              left: 0,
              right: 0,
              bottom: 7,
              child: Center(child: label),
            ),
        ],
      );
    }
    final parts = [
      icon,
      if (layout.labelBehavior != SmartNavLabelBehavior.never) label,
    ];
    if (layout.horizontal) {
      return Padding(
        padding: EdgeInsetsDirectional.only(start: layout.alignStart ? 16 : 0),
        child: Row(
          mainAxisAlignment: layout.alignStart
              ? MainAxisAlignment.start
              : MainAxisAlignment.center,
          children: parts,
        ),
      );
    }
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: parts);
  }

  Color _fade(Color color) =>
      item.enabled ? color : color.withValues(alpha: color.a * 0.38);

  Widget _icon(BuildContext context) {
    final palette = details.palette;
    final raised = layout.raisedSize > 0;
    final rest = _fade(
      raised ? palette.onIndicator : item.color ?? palette.inactive,
    );
    final active = _fade(
      raised
          ? palette.onIndicator
          : item.activeColor ??
                (layout.iconOnIndicator ? palette.onIndicator : palette.active),
    );
    final size = details.config.iconSize;
    final engine = item.animation == null
        ? details.engine
        : details.engine.withAnimation(item.animation!);
    final progress = details.animator.progress(item.id);
    final normal = item.iconWidget ?? Icon(item.icon);
    final chosen =
        item.activeIconWidget ??
        (item.activeIcon == null ? normal : Icon(item.activeIcon));
    final badge = item.effectiveBadge;

    Widget glyph(double t, double tint) => IconTheme.merge(
      data: IconThemeData(color: Color.lerp(rest, active, tint), size: size),
      child: SizedBox.square(
        dimension: size,
        child: Center(child: t < 0.5 ? normal : chosen),
      ),
    );

    Widget wrapBadge(Widget child) => SmartBadge(
      config: badge,
      backgroundColor: palette.badge,
      foregroundColor: palette.onBadge,
      builder: widget.builders.badge == null
          ? null
          : (context) => widget.builders.badge!(context, item, badge),
      child: child,
    );

    Widget moving = AnimatedBuilder(
      animation: details.animator,
      builder: (context, _) {
        final t = progress.value.clamp(0.0, 1.0);
        final distance = details.selectedIndex < 0
            ? 0
            : (widget.index - details.selectedIndex).abs();
        final motion = engine.itemMotion(
          t,
          pulse: details.animator.pulse.value,
          distance: distance,
        );
        final covered = details.coverage(widget.index);
        // The lens under a sliding finger enlarges what it passes.
        final lens =
            0.16 *
            details.engine.motion.intensity *
            details.animator.grip.value *
            covered;
        final scale = motion.scale * (1 + lens);
        Widget result = glyph(t, layout.iconOnIndicator ? covered : t);
        if (motion.rotation != 0) {
          result = Transform.rotate(angle: motion.rotation, child: result);
        }
        result = wrapBadge(result);
        if (raised) {
          result = DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _fade(palette.indicator),
              boxShadow: details.highContrast
                  ? null
                  : [
                      BoxShadow(
                        color: palette.indicator.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: SizedBox.square(
              dimension: layout.raisedSize,
              child: Center(child: result),
            ),
          );
        }
        if (motion.opacity < 1) {
          result = Opacity(opacity: motion.opacity, child: result);
        }
        if (motion.glow > 0 || motion.ripple > 0) {
          result = CustomPaint(
            painter: _LightPainter(
              color: active,
              glow: motion.glow,
              ripple: motion.ripple,
            ),
            child: result,
          );
        }
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..translateByDouble(0, motion.dy - layout.lift * covered, 0, 1)
            ..scaleByDouble(scale, scale, 1, 1),
          child: result,
        );
      },
    );
    if (widget.builders.animation case final wrap?) {
      moving = wrap(context, item, progress, moving);
    }
    if (raised) return moving;
    return SizedBox(
      width: layout.horizontal ? size : null,
      height: layout.iconBox.height,
      child: Center(child: moving),
    );
  }

  Widget _label() {
    final palette = details.palette;
    final rest = layout.labelStyle
        .copyWith(color: palette.inactive)
        .merge(item.labelStyle);
    final active = layout.activeLabelStyle
        .copyWith(
          color:
              item.activeColor ??
              (layout.labelOnIndicator ? palette.onIndicator : palette.active),
        )
        .merge(item.activeLabelStyle);
    final progress = details.animator.progress(item.id);
    return AnimatedBuilder(
      animation: details.animator,
      builder: (context, _) {
        final t = progress.value.clamp(0.0, 1.0);
        final tint = layout.labelOnIndicator
            ? details.coverage(widget.index)
            : t;
        final style = TextStyle.lerp(
          rest,
          active,
          t,
        )!.copyWith(color: Color.lerp(rest.color, active.color, tint));
        final Widget text = _FittingLabel(
          text: item.label,
          maxWidth: layout.labelMaxWidth,
          maxTextScale: layout.maxTextScale,
          style: style.copyWith(color: _fade(style.color!)),
        );
        final reveal =
            layout.labelBehavior == SmartNavLabelBehavior.selectedOnly;
        if (reveal && t == 0) return const SizedBox.shrink();
        final shown = reveal && t < 1
            ? ClipRect(
                child: Align(
                  alignment: layout.horizontal
                      ? AlignmentDirectional.centerStart
                      : Alignment.topCenter,
                  widthFactor: layout.horizontal ? t : 1,
                  heightFactor: layout.horizontal ? 1 : t,
                  child: Opacity(opacity: t, child: text),
                ),
              )
            : text;
        final lens =
            0.08 *
            details.engine.motion.intensity *
            details.animator.grip.value *
            details.coverage(widget.index);
        return Padding(
          padding: layout.horizontal
              ? EdgeInsetsDirectional.only(
                  start: SmartItemLayout.horizontalGap * (reveal ? t : 1),
                )
              : EdgeInsets.only(
                  top: layout.raisedSize > 0
                      ? 0
                      : SmartItemLayout.gap * (reveal ? t : 1),
                ),
          child: lens == 0
              ? shown
              : Transform.scale(scale: 1 + lens, child: shown),
        );
      },
    );
  }
}

/// A label that shrinks by up to a fifth before it is cut off.
class _FittingLabel extends StatelessWidget {
  const _FittingLabel({
    required this.text,
    required this.maxWidth,
    required this.maxTextScale,
    required this.style,
  });

  final String text;
  final double maxWidth;
  final double maxTextScale;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: maxWidth),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth / 0.8),
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          textScaler: MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: maxTextScale),
          style: style,
        ),
      ),
    ),
  );
}

class _LightPainter extends CustomPainter {
  const _LightPainter({
    required this.color,
    required this.glow,
    required this.ripple,
  });

  final Color color;
  final double glow;
  final double ripple;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    if (glow > 0) {
      canvas.drawCircle(
        center,
        size.shortestSide * 0.7,
        Paint()
          ..color = color.withValues(alpha: 0.4 * glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }
    if (ripple > 0) {
      canvas.drawCircle(
        center,
        size.shortestSide * (0.4 + 1.1 * ripple),
        Paint()..color = color.withValues(alpha: 0.28 * (1 - ripple)),
      );
    }
  }

  @override
  bool shouldRepaint(_LightPainter oldDelegate) =>
      color != oldDelegate.color ||
      glow != oldDelegate.glow ||
      ripple != oldDelegate.ripple;
}
