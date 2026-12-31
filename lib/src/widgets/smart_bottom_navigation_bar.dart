import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../core/scroll_tracker.dart';
import '../core/smart_nav_geometry.dart';
import '../core/smart_nav_state.dart';
import '../models/smart_nav_item.dart';
import '../models/smart_nav_scroll_behavior.dart';
import '../styles/dynamic_island/island_body.dart';
import '../styles/smart_nav_details.dart';
import 'smart_center_action.dart';
import 'smart_navigation_item.dart';

/// A bottom navigation bar with 13 styles and 16 animations.
///
/// Put it in [Scaffold.bottomNavigationBar]. Set [Scaffold.extendBody] to true
/// for styles that float, are translucent or rise above the bar, so that the
/// page continues behind them.
///
/// ```dart
/// SmartBottomNavigationBar(
///   currentIndex: index,
///   onTap: (value) => setState(() => index = value),
///   items: const [
///     SmartNavItem(id: 'home', icon: Icons.home_outlined, label: 'Home'),
///     SmartNavItem(id: 'cart', icon: Icons.shopping_cart, label: 'Cart'),
///   ],
/// )
/// ```
class SmartBottomNavigationBar extends SmartNavWidget {
  /// Creates a bar. See [SmartNavWidget] for who owns the selection.
  const SmartBottomNavigationBar({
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
    this.floating,
    this.centerAction,
    this.scrollController,
    this.scrollBehavior = const SmartNavScrollBehavior(),
    this.safeArea = true,
  });

  /// Whether the bar floats above the page. Defaults to the style. The dynamic
  /// island always floats.
  final bool? floating;

  /// A button between the items, in the notch of [SmartNavStyle.notched].
  /// The dynamic island does not show it.
  final SmartNavAction? centerAction;

  /// The controller of the page, for hiding the bar while scrolling.
  final ScrollController? scrollController;

  /// When the bar hides and shows by itself.
  final SmartNavScrollBehavior scrollBehavior;

  /// Whether to stay clear of the home indicator and cutouts.
  final bool safeArea;

  @override
  State<SmartBottomNavigationBar> createState() =>
      _SmartBottomNavigationBarState();
}

class _SmartBottomNavigationBarState extends State<SmartBottomNavigationBar>
    with
        TickerProviderStateMixin<SmartBottomNavigationBar>,
        SmartNavStateMixin<SmartBottomNavigationBar> {
  late final AnimationController _visibility = AnimationController(
    vsync: this,
    value: nav.isVisible ? 1 : 0,
  );
  late bool _shows = nav.isVisible;
  final _tracker = ScrollTracker();
  final _measurer = SmartLabelMeasurer();
  final _itemsKey = GlobalKey();
  String? _passedId;

  @override
  void initState() {
    super.initState();
    widget.scrollController?.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(SmartBottomNavigationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_onScroll);
      widget.scrollController?.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_onScroll);
    _visibility.dispose();
    super.dispose();
  }

  void _onScroll() {
    final positions = widget.scrollController!.positions;
    // With several scroll views there is no single direction to follow.
    if (positions.length != 1 || !mounted) return;
    final position = positions.first;
    _tracker.update(
      metrics: position,
      direction: position.userScrollDirection,
      behavior: widget.scrollBehavior,
      controller: nav,
      mayHide:
          !MediaQuery.accessibleNavigationOf(context) &&
          !shownItems.any((item) => focusNodeOf(item.id).hasFocus),
    );
  }

  void _syncVisibility(bool reduced) {
    final behavior = widget.scrollBehavior;
    final keyboard =
        behavior.canHide &&
        behavior.hideWithKeyboard &&
        MediaQuery.viewInsetsOf(context).bottom > 0;
    final shows = nav.isVisible && !keyboard;
    final target = shows ? 1.0 : 0.0;
    if (reduced) {
      _shows = shows;
      _visibility.value = target;
    } else if (shows != _shows) {
      _shows = shows;
      _visibility.animateTo(
        target,
        duration: behavior.duration,
        curve: behavior.curve,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = resolveLook(context);
    final shown = shownItems;
    final selected = syncSelection(shown, look);
    _syncVisibility(look.engine.reduced);
    if (shown.isEmpty) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _visibility,
      builder: (context, child) {
        final hidden = _visibility.value == 0;
        return ExcludeFocus(
          excluding: hidden,
          child: ExcludeSemantics(
            excluding: hidden,
            child: IgnorePointer(
              ignoring: hidden,
              // The bar slides out below the screen and gives its room to the
              // page.
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: _visibility.value,
                child: Visibility(
                  visible: !hidden,
                  maintainState: true,
                  maintainAnimation: true,
                  maintainSize: true,
                  child: child!,
                ),
              ),
            ),
          ),
        );
      },
      child: Material(
        type: MaterialType.transparency,
        child: withKeyboard(
          shown: shown,
          axis: Axis.horizontal,
          child: LayoutBuilder(
            builder: (context, constraints) => _bar(
              context,
              look,
              shown,
              selected,
              constraints.hasBoundedWidth
                  ? constraints.maxWidth
                  : MediaQuery.sizeOf(context).width,
            ),
          ),
        ),
      ),
    );
  }

  Widget _bar(
    BuildContext context,
    SmartNavLook look,
    List<SmartNavItem> shown,
    int selected,
    double available,
  ) {
    final (:config, :spec) = (config: look.config, spec: look.spec);
    final safe = widget.safeArea
        ? MediaQuery.paddingOf(context)
        : EdgeInsets.zero;
    final isIsland = look.style == SmartNavStyle.dynamicIsland;
    final floating = isIsland || (widget.floating ?? spec.floating);
    final margin = floating
        ? EdgeInsets.fromLTRB(
            math.max(config.margin.left, safe.left),
            config.margin.top,
            math.max(config.margin.right, safe.right),
            math.max(config.margin.bottom, safe.bottom),
          )
        : EdgeInsets.zero;
    final inset = floating ? EdgeInsets.zero : safe;
    var width = math.max(0.0, available - margin.horizontal);
    if (floating) width = math.min(width, config.maxWidth);
    if (isIsland) width = math.min(width, shown.length * 68.0 + 16);

    final sizes = _measurer.measure(context, shown, look);
    final labels = look.labelBehavior;
    final labelHeight = labels == SmartNavLabelBehavior.never
        ? 0.0
        : sizes.fold(0.0, (most, size) => math.max(most, size.height));
    final iconBox = spec.iconBox == null
        ? Size.square(config.iconSize)
        : Size(
            math.max(spec.iconBox!.width, config.iconSize),
            math.max(spec.iconBox!.height, config.iconSize),
          );
    final block = spec.horizontal
        ? math.max(iconBox.height, labelHeight)
        : iconBox.height +
              (labelHeight == 0 ? 0 : labelHeight + SmartItemLayout.gap);
    final height = math.max(
      math.max(spec.minHeight, config.minHeight ?? 0),
      block + 18,
    );
    final iconCenter = spec.horizontal
        ? height / 2
        : (height - block) / 2 + iconBox.height / 2;

    final action = isIsland ? null : widget.centerAction;
    final notched = look.style == SmartNavStyle.notched;
    final actionSize = notched
        ? config.notch.actionSize
        : math.min(config.notch.actionSize, height - 12);
    final geometry = _geometry(
      look: look,
      count: shown.length,
      start: inset.left + 4,
      extent: math.max(0, width - inset.horizontal - 8),
      height: height,
      labelWidths: [for (final size in sizes) size.width],
      gap: action == null ? 0 : actionSize + config.notch.margin * 2 + 12,
    );

    final radius = floating
        ? math.min(
            config.borderRadius ??
                (look.style == SmartNavStyle.liquidGlass
                    ? look.glass.borderRadius
                    : spec.radius),
            height / 2,
          )
        : 0.0;
    final resting = geometry.rects((i) => i == selected ? 1 : 0);
    final details = SmartNavDetails(
      size: Size(width, height + inset.bottom),
      contentHeight: height,
      items: shown,
      selectedIndex: selected,
      animator: animator,
      engine: look.engine,
      geometry: geometry,
      palette: look.palette,
      config: config,
      glass: look.glass,
      radius: radius,
      floating: floating,
      elevation: look.highContrast ? 0 : config.elevation ?? spec.elevation,
      brightness: look.brightness,
      highContrast: look.highContrast,
      iconBox: iconBox,
      iconCenter: iconCenter,
      actionCenter: action == null
          ? null
          : Offset(geometry.gapCenter(resting), notched ? 0 : height / 2),
    );

    final raised =
        spec.raisedId != null && shown.any((item) => item.id == spec.raisedId)
        ? spec.raisedSize
        : 0.0;
    // How far something rises above the surface.
    final overflow = [
      0.0,
      if (raised > 0) raised / 2 - 6,
      if (notched && action != null) actionSize / 2,
      if (spec.lift > 0) config.iconSize * 0.95 - (iconCenter - spec.lift),
      if (look.style == SmartNavStyle.morphing) config.morph.bulge,
    ].reduce(math.max);

    final layouts = [
      for (var i = 0; i < shown.length; i++)
        SmartItemLayout(
          labelBehavior: labels,
          iconBox: iconBox,
          labelMaxWidth: math.max(1, _labelRoom(look, geometry, i)),
          labelStyle: look.labelStyle,
          activeLabelStyle: look.activeLabelStyle,
          maxTextScale: config.maxTextScale,
          horizontal: spec.horizontal,
          iconOnIndicator: spec.iconOnIndicator,
          labelOnIndicator: spec.labelOnIndicator,
          lift: spec.lift,
          raisedSize: shown[i].id == spec.raisedId ? raised : 0,
          ripple:
              spec.ripple || look.engine.animation == SmartNavAnimation.ripple,
        ),
    ];

    final Widget surface;
    if (isIsland) {
      surface = SmartIslandBody(
        details: details,
        background: _background(context, look, details),
        indicator: _indicator(context, look, details),
        items: _items(details, layouts, 0),
        actions: config.island.actionsFor?.call(selectedId) ?? const [],
        labelStyle: look.activeLabelStyle,
        maxTextScale: config.maxTextScale,
        expanded: nav.isExpanded,
        onExpand: nav.expand,
        onCollapse: nav.collapse,
      );
    } else {
      surface = SizedBox(
        width: width,
        height: height + inset.bottom + overflow,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              top: overflow,
              child: _background(context, look, details),
            ),
            if (_indicator(context, look, details) case final indicator?)
              Positioned.fill(top: overflow, child: indicator),
            Positioned.fill(
              child: _items(details, layouts, overflow, slides: spec.lens),
            ),
            if (look.delegate.overlay(context, details) case final overlay?)
              Positioned.fill(top: overflow, child: overlay),
            if (action != null)
              Positioned(
                left: details.actionCenter!.dx - actionSize / 2,
                top: overflow + details.actionCenter!.dy - actionSize / 2,
                child: SmartCenterAction(
                  action: action,
                  size: actionSize,
                  shape: config.notch.actionShape,
                  still: look.engine.isStill,
                ),
              ),
          ],
        ),
      );
    }
    return Padding(
      padding: margin,
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: surface,
      ),
    );
  }

  Widget _background(
    BuildContext context,
    SmartNavLook look,
    SmartNavDetails details,
  ) {
    final builders = widget.builders;
    if (builders.background case final build?) return build(context, details);
    if (builders.backgroundPainter case final create?) {
      return RepaintBoundary(child: CustomPaint(painter: create(details)));
    }
    return look.delegate.background(context, details);
  }

  Widget? _indicator(
    BuildContext context,
    SmartNavLook look,
    SmartNavDetails details,
  ) {
    if (details.selectedIndex < 0) return null;
    if (widget.builders.indicator case final build?) {
      return IgnorePointer(child: build(context, details));
    }
    return look.delegate.indicator(context, details);
  }

  SmartNavGeometry _geometry({
    required SmartNavLook look,
    required int count,
    required double start,
    required double extent,
    required double height,
    required List<double> labelWidths,
    required double gap,
  }) {
    final config = look.config;
    final room = math.max(0.0, extent - gap);
    final equal = room / count;
    final gapIndex = gap == 0
        ? -1
        : switch (config.notch.position) {
            SmartNavActionPosition.start => 0,
            SmartNavActionPosition.center => (count / 2).ceil(),
            SmartNavActionPosition.end => count,
          };
    // Both sides of the gap get the same room, so that a centre action is in
    // the middle also with an odd number of items.
    var rest = gapIndex > 0 && gapIndex < count && !look.spec.horizontal
        ? [
            for (var i = 0; i < count; i++)
              room / 2 / (i < gapIndex ? gapIndex : count - gapIndex),
          ]
        : List.filled(count, equal);
    var grown = rest;
    if (look.spec.horizontal) {
      final showsLabel = look.labelBehavior != SmartNavLabelBehavior.never;
      final most = math.max(equal, room - (count - 1) * 48);
      final needed = [
        for (final width in labelWidths)
          math.min(
            most,
            config.iconSize +
                32 +
                config.pill.inset * 2 +
                (showsLabel ? width + SmartItemLayout.horizontalGap : 0),
          ),
      ];
      if (look.labelBehavior == SmartNavLabelBehavior.always) {
        rest = grown = needed;
      } else {
        grown = needed;
        final widest = needed.reduce(math.max);
        rest = List.filled(
          count,
          count == 1 ? widest : math.max(48, (room - widest) / (count - 1)),
        );
      }
    } else if (look.engine.animation == SmartNavAnimation.expand) {
      grown = [for (final size in rest) size * 1.45];
    }
    return SmartNavGeometry(
      rest: rest,
      grown: grown,
      start: start,
      extent: extent,
      cross: height,
      mirrored: Directionality.of(context) == TextDirection.rtl,
      gap: gap,
      gapIndex: gapIndex,
    );
  }

  double _labelRoom(SmartNavLook look, SmartNavGeometry geometry, int index) {
    if (!look.spec.horizontal) {
      // The smallest width the item has while its label shows.
      final other = geometry.count == 1 ? 0 : (index + 1) % geometry.count;
      final shownOnlySelected =
          look.labelBehavior == SmartNavLabelBehavior.selectedOnly;
      return geometry
              .rects(
                (i) => i == (shownOnlySelected ? index : other) ? 1 : 0,
              )[index]
              .width -
          6;
    }
    final width = geometry.rects((i) => i == index ? 1 : 0)[index].width;
    return width -
        look.config.iconSize -
        SmartItemLayout.horizontalGap -
        look.config.pill.inset * 2 -
        16;
  }

  void _onItemTap(SmartNavItem item) {
    final again = item.id == selectedId;
    select(item);
    final look = resolveLook(context);
    if (look.style == SmartNavStyle.dynamicIsland &&
        (again || look.config.island.collapseAfterSelection)) {
      nav.collapse();
    }
  }

  Widget _items(
    SmartNavDetails details,
    List<SmartItemLayout> layouts,
    double overflow, {
    bool slides = false,
  }) {
    final Widget items = CustomMultiChildLayout(
      key: _itemsKey,
      delegate: _ItemsDelegate(details, layouts, overflow),
      children: [
        for (final (i, item) in details.items.indexed)
          LayoutId(
            key: ValueKey(item.id),
            id: item.id,
            child: SmartNavigationItem(
              item: item,
              index: i,
              details: details,
              layout: layouts[i],
              focusNode: focusNodeOf(item.id),
              builders: widget.builders,
              onTap: () => _onItemTap(item),
            ),
          ),
      ],
    );
    final magnetic = details.engine.animation == SmartNavAnimation.magnetic;
    if (!magnetic && !slides) return items;
    double positionOf(Offset point) =>
        SmartNavGeometry.positionAt(details.itemRects, point, false);
    final draggable = GestureDetector(
      // Screen readers select the items themselves.
      excludeFromSemantics: true,
      onHorizontalDragStart: (_) => _passedId = selectedId,
      onHorizontalDragUpdate: (drag) {
        final position = positionOf(drag.localPosition);
        animator.drag(position, smooth: !magnetic);
        if (magnetic) return;
        final item = details.items[position.round()];
        if (item.id != _passedId && item.enabled) {
          _passedId = item.id;
          tick();
        }
      },
      onHorizontalDragCancel: animator.release,
      onHorizontalDragEnd: (_) {
        // The place of the finger, which the indicator may not have reached.
        final index = animator.to.round().clamp(0, details.items.length - 1);
        final item = details.items[index];
        // A slide has already vibrated on its way.
        if (item.id != selectedId) select(item, ticks: magnetic);
        // Without a new selection the indicator goes back.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) animator.release();
        });
        WidgetsBinding.instance.ensureVisualUpdate();
      },
      child: items,
    );
    if (!magnetic) return draggable;
    return MouseRegion(
      onHover: details.engine.isStill
          ? null
          : (event) => animator.drag(positionOf(event.localPosition)),
      onExit: (_) => animator.release(),
      child: draggable,
    );
  }
}

/// Places the items. It follows the animation without rebuilding them.
class _ItemsDelegate extends MultiChildLayoutDelegate {
  _ItemsDelegate(this.details, this.layouts, this.overflow)
    : super(relayout: _resizes(details) ? details.animator : null);

  final SmartNavDetails details;
  final List<SmartItemLayout> layouts;
  final double overflow;

  static bool _resizes(SmartNavDetails details) {
    final geometry = details.geometry;
    for (var i = 0; i < geometry.count; i++) {
      if (geometry.rest[i] != geometry.grown[i]) return true;
    }
    return false;
  }

  @override
  void performLayout(Size size) {
    final rects = details.itemRects;
    for (final (i, item) in details.items.indexed) {
      // A raised item also takes taps above the surface.
      final up = layouts[i].raisedSize > 0 ? overflow : 0.0;
      final rect = rects[i];
      layoutChild(
        item.id,
        BoxConstraints.tight(Size(rect.width, rect.height + up)),
      );
      positionChild(item.id, Offset(rect.left, overflow - up));
    }
  }

  @override
  bool shouldRelayout(_ItemsDelegate oldDelegate) => true;
}
