import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../core/smart_nav_geometry.dart';
import '../core/smart_nav_state.dart';
import '../painters/surface_painter.dart';
import '../styles/smart_nav_details.dart';
import 'smart_indicator.dart';
import 'smart_navigation_item.dart';

/// Navigation at the side of wide windows.
///
/// It uses the same items, controller, theme and animations as the bar. The
/// glass, gradient, neon and dynamic island styles keep their surface. The
/// others use a plain one, because their shapes belong to a horizontal bar.
class SmartNavigationRail extends SmartNavWidget {
  /// Creates a rail.
  const SmartNavigationRail({
    super.key,
    super.items,
    super.currentIndex,
    super.currentId,
    super.controller,
    super.onTap,
    super.onItemSelected,
    super.style,
    super.animation,
    super.motion,
    super.theme,
    super.config,
    super.glassConfig,
    super.builders,
    super.enableHapticFeedback,
    super.announceSelection,
    this.extended = false,
    this.floating = false,
    this.width = 84,
    this.extendedWidth = 232,
    this.leading,
    this.trailing,
    this.itemsAlignment = Alignment.topCenter,
  });

  /// Whether labels are next to the icons.
  final bool extended;

  /// Whether the rail has rounded corners and a margin.
  final bool floating;

  /// The width while not [extended].
  final double width;

  /// The width while [extended].
  final double extendedWidth;

  /// Shown above the items, such as a logo.
  final Widget? leading;

  /// Shown at the bottom, such as an avatar.
  final Widget? trailing;

  /// Where the items are when there is more room than needed.
  final Alignment itemsAlignment;

  @override
  State<SmartNavigationRail> createState() => _SmartNavigationRailState();
}

class _SmartNavigationRailState extends State<SmartNavigationRail>
    with
        TickerProviderStateMixin<SmartNavigationRail>,
        SmartNavStateMixin<SmartNavigationRail> {
  final _measurer = SmartLabelMeasurer();

  @override
  Widget build(BuildContext context) {
    final look = resolveLook(context);
    final shown = shownItems;
    final selected = syncSelection(shown, look);
    if (shown.isEmpty || !nav.isVisible) return const SizedBox.shrink();
    final config = look.config;
    final direction = Directionality.of(context);
    final safe = MediaQuery.paddingOf(context);
    final sideInset = direction == TextDirection.rtl ? safe.right : safe.left;
    final extended = widget.extended;
    final width = extended ? widget.extendedWidth : widget.width;

    final sizes = _measurer.measure(context, shown, look);
    final labels = extended ? SmartNavLabelBehavior.always : look.labelBehavior;
    final labelHeight = labels == SmartNavLabelBehavior.never
        ? 0.0
        : sizes.fold(0.0, (most, size) => math.max(most, size.height));
    final iconBox = Size(
      math.min(56, width - 16),
      math.max(32, config.iconSize + 8),
    );
    final block = extended
        ? math.max(iconBox.height, labelHeight)
        : iconBox.height +
              (labelHeight == 0 ? 0 : labelHeight + SmartItemLayout.gap);
    final itemHeight = math.max(extended ? 52.0 : 60.0, block + 12);
    final extent = itemHeight * shown.length;
    final plainSizes = List.filled(shown.length, itemHeight);
    final radius = widget.floating
        ? config.borderRadius ?? look.spec.radius
        : 0.0;

    final details = SmartNavDetails(
      size: Size(width, extent),
      contentHeight: extent,
      items: shown,
      selectedIndex: selected,
      animator: animator,
      engine: look.engine,
      geometry: SmartNavGeometry(
        rest: plainSizes,
        grown: plainSizes,
        start: 0,
        extent: extent,
        crossStart: 8,
        cross: width - 16,
        vertical: true,
      ),
      palette: look.palette,
      config: config,
      glass: look.glass.copyWith(dynamicLighting: false),
      radius: radius,
      floating: widget.floating,
      elevation: look.highContrast || !widget.floating
          ? 0
          : config.elevation ?? look.spec.elevation,
      brightness: look.brightness,
      highContrast: look.highContrast,
      iconBox: iconBox,
      iconCenter: extended
          ? itemHeight / 2
          : (itemHeight - block) / 2 + iconBox.height / 2,
    );
    final layout = SmartItemLayout(
      labelBehavior: labels,
      iconBox: iconBox,
      labelMaxWidth: extended
          ? width -
                16 -
                16 -
                config.iconSize -
                SmartItemLayout.horizontalGap -
                12
          : width - 20,
      labelStyle: look.labelStyle,
      activeLabelStyle: look.activeLabelStyle,
      maxTextScale: config.maxTextScale,
      horizontal: extended,
      alignStart: extended,
      iconOnIndicator: true,
      labelOnIndicator: extended,
      ripple: look.spec.ripple,
    );

    final items = SizedBox(
      width: width,
      height: extent,
      child: Stack(
        children: [
          if (selected >= 0)
            Positioned.fill(
              child: widget.builders.indicator != null
                  ? IgnorePointer(
                      child: widget.builders.indicator!(context, details),
                    )
                  : _indicator(details, extended),
            ),
          for (final (i, item) in shown.indexed)
            Positioned(
              key: ValueKey(item.id),
              left: 8,
              right: 8,
              top: i * itemHeight,
              height: itemHeight,
              child: SmartNavigationItem(
                item: item,
                index: i,
                details: details,
                layout: layout,
                focusNode: focusNodeOf(item.id),
                builders: widget.builders,
                onTap: () => select(item),
              ),
            ),
        ],
      ),
    );

    final margin = widget.floating ? 12.0 : 0.0;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: widget.floating ? sideInset + margin : 0,
        top: margin == 0 ? 0 : math.max(margin, safe.top),
        bottom: margin == 0 ? 0 : math.max(margin, safe.bottom),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SizedBox(
          width: width + (widget.floating ? 0 : sideInset),
          child: Stack(
            children: [
              Positioned.fill(child: _background(context, look, details)),
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: widget.floating ? 0 : sideInset,
                  top: (widget.floating ? 0 : safe.top) + 12,
                  bottom: (widget.floating ? 0 : safe.bottom) + 12,
                ),
                child: Column(
                  children: [
                    if (widget.leading != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: widget.leading,
                      ),
                    Expanded(
                      child: Align(
                        alignment: widget.itemsAlignment,
                        child: SingleChildScrollView(
                          child: withKeyboard(
                            shown: shown,
                            axis: Axis.vertical,
                            child: items,
                          ),
                        ),
                      ),
                    ),
                    ?widget.trailing,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _background(
    BuildContext context,
    SmartNavLook look,
    SmartNavDetails details,
  ) {
    if (widget.builders.background case final build?) {
      return build(context, details);
    }
    if (widget.builders.backgroundPainter case final create?) {
      return CustomPaint(painter: create(details));
    }
    return switch (look.style) {
      SmartNavStyle.liquidGlass ||
      SmartNavStyle.gradient ||
      SmartNavStyle.neon ||
      SmartNavStyle.dynamicIsland => look.delegate.background(context, details),
      _ => CustomPaint(painter: SurfacePainter.plain(details)),
    };
  }

  Widget _indicator(SmartNavDetails details, bool extended) => SmartIndicator(
    details: details,
    paint: (canvas, frame) {
      final box = details.iconBox;
      final stretch =
          frame.rect.height / (details.contentHeight / details.items.length);
      final rect = extended
          ? Rect.fromCenter(
              center: frame.rect.center,
              width: math.max(0, frame.rect.width),
              height: math.max(0, frame.rect.height - 6),
            )
          : Rect.fromCenter(
              center: Offset(
                frame.rect.center.dx,
                frame.rect.center.dy -
                    details.contentHeight / details.items.length / 2 +
                    details.iconCenter,
              ),
              width: box.width,
              height: box.height * stretch,
            );
      final color = details.palette.indicator;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(math.min(20, rect.shortestSide / 2)),
        ),
        Paint()..color = color.withValues(alpha: color.a * frame.opacity),
      );
    },
  );
}
