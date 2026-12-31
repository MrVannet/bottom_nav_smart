import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../animations/smart_animation_engine.dart';
import '../animations/smart_nav_animator.dart';
import '../builders/smart_nav_builders.dart';
import '../controllers/smart_nav_controller.dart';
import '../models/smart_glass_config.dart';
import '../models/smart_nav_config.dart';
import '../models/smart_nav_item.dart';
import '../models/smart_nav_motion.dart';
import '../styles/smart_nav_style_delegate.dart';
import '../styles/smart_nav_styles.dart';
import '../themes/smart_nav_palette.dart';
import '../themes/smart_nav_theme.dart';
import 'enums.dart';

/// What the bar and the rail have in common.
///
/// The selection has one owner:
///
/// * the app, with [currentIndex] or [currentId]. The widget only reports taps
///   and changes when the app passes a new value.
/// * a [controller], which also changes on taps.
/// * the widget itself, when none of these is given.
abstract class SmartNavWidget extends StatefulWidget {
  /// Creates the common part.
  const SmartNavWidget({
    super.key,
    this.items = const [],
    this.currentIndex,
    this.currentId,
    this.controller,
    this.onTap,
    this.onItemSelected,
    this.style,
    this.animation,
    this.motion,
    this.theme,
    this.config,
    this.glassConfig,
    this.builders = const SmartNavBuilders(),
    this.enableHapticFeedback = false,
    this.announceSelection = true,
  }) : assert(
         (currentIndex == null ? 0 : 1) +
                 (currentId == null ? 0 : 1) +
                 (controller == null ? 0 : 1) <=
             1,
         'Use only one of currentIndex, currentId and controller. '
         'The selection needs a single owner.',
       );

  /// The items. Leave this empty when the [controller] owns the items.
  final List<SmartNavItem> items;

  /// The position of the selected item in [items], hidden items included.
  ///
  /// Nothing is marked when the position does not exist or its item is hidden.
  final int? currentIndex;

  /// The id of the selected item. Unlike [currentIndex], it stays correct when
  /// items are added, removed or moved.
  final String? currentId;

  /// Controls the selection, the visibility and, optionally, the items.
  final SmartNavController? controller;

  /// Called with the position in [items] on every tap, also on the selected
  /// item.
  final ValueChanged<int>? onTap;

  /// Called with the item on every tap, after [onTap].
  final ValueChanged<SmartNavItem>? onItemSelected;

  /// The look. Defaults to the theme, then to [SmartNavStyle.liquidGlass].
  final SmartNavStyle? style;

  /// The animation. Defaults to the theme, then to the style.
  final SmartNavAnimation? animation;

  /// Timing and strength of the animation.
  final SmartNavMotion? motion;

  /// Changes to the theme for this widget only.
  final SmartNavThemeData? theme;

  /// Sizes and the options of each style.
  final SmartNavConfig? config;

  /// The look of the glass of [SmartNavStyle.liquidGlass].
  final SmartGlassConfig? glassConfig;

  /// Replacements for parts of the style.
  final SmartNavBuilders builders;

  /// Whether choosing another item gives a light vibration.
  final bool enableHapticFeedback;

  /// Whether screen readers are told about a selection that was not made by
  /// a tap on the navigation.
  final bool announceSelection;
}

/// The settings after theme, widget and style are combined.
@immutable
class SmartNavLook {
  /// Creates the settings.
  const SmartNavLook({
    required this.style,
    required this.delegate,
    required this.spec,
    required this.theme,
    required this.config,
    required this.glass,
    required this.palette,
    required this.engine,
    required this.highContrast,
    required this.labelStyle,
    required this.activeLabelStyle,
  });

  /// The style.
  final SmartNavStyle style;

  /// Draws the style.
  final SmartNavStyleDelegate delegate;

  /// The measurements of the style.
  final SmartNavStyleSpec spec;

  /// The combined theme.
  final SmartNavThemeData theme;

  /// Sizes and options.
  final SmartNavConfig config;

  /// The glass.
  final SmartGlassConfig glass;

  /// The colours.
  final SmartNavPalette palette;

  /// The rules of the movement.
  final SmartAnimationEngine engine;

  /// Whether the strongest contrast is asked for.
  final bool highContrast;

  /// The style of labels, without colour.
  final TextStyle labelStyle;

  /// The style of the selected label, without colour.
  final TextStyle activeLabelStyle;

  /// Whether the surface is light or dark.
  Brightness get brightness =>
      ThemeData.estimateBrightnessForColor(palette.background);

  /// When labels show.
  SmartNavLabelBehavior get labelBehavior =>
      config.labelBehavior ??
      (engine.animation == SmartNavAnimation.collapse &&
              spec.labelBehavior == SmartNavLabelBehavior.always
          ? SmartNavLabelBehavior.selectedOnly
          : spec.labelBehavior);
}

/// The behaviour that the bar and the rail have in common.
mixin SmartNavStateMixin<T extends SmartNavWidget>
    on State<T>, TickerProviderStateMixin<T> {
  SmartNavController? _internal;
  late SmartNavController _attached;
  final Map<String, FocusNode> _focusNodes = {};
  String? _shownId;
  String? _tappedId;

  /// Runs the animations.
  late final SmartNavAnimator animator = SmartNavAnimator(this);

  /// The controller in use: the one of the app, or an internal one.
  SmartNavController get nav => _attached;

  /// All items, hidden ones included.
  List<SmartNavItem> get allItems => nav.items;

  /// The items that show.
  List<SmartNavItem> get shownItems => [
    for (final item in allItems)
      if (item.visible) item,
  ];

  bool get _isControlled =>
      widget.currentIndex != null || widget.currentId != null;

  /// The id of the selected item if it shows, or null.
  String? get selectedId {
    final items = allItems;
    final SmartNavItem? item;
    if (widget.currentIndex case final index?) {
      item = items.elementAtOrNull(index < 0 ? items.length : index);
    } else {
      final id = _isControlled ? widget.currentId : nav.selectedId;
      item = items.where((item) => item.id == id).firstOrNull;
    }
    return item != null && item.visible ? item.id : null;
  }

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final old = _attached;
      old.removeListener(_onController);
      _attach(startId: old.isDisposed ? null : old.selectedId);
    } else {
      _syncItems();
    }
  }

  void _attach({String? startId}) {
    final given = widget.controller;
    if (given != null) {
      _internal?.dispose();
      _internal = null;
    }
    _attached = given ?? (_internal ??= SmartNavController(initialId: startId));
    _attached.addListener(_onController);
    _syncItems();
  }

  void _syncItems() {
    assert(
      !nav.ownsItems || widget.items.isEmpty,
      'The controller already has items. Pass items to the widget or to the '
      'controller, not to both.',
    );
    if (nav.syncItems(widget.items)) {
      // Listeners may rebuild, which is not allowed during a build.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => nav.notifyAfterSync(),
      );
    }
  }

  void _onController() {
    if (mounted) setState(onControllerChanged);
  }

  /// Called when the controller notifies.
  @protected
  void onControllerChanged() {}

  @override
  void dispose() {
    _attached.removeListener(_onController);
    _internal?.dispose();
    animator.dispose();
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  /// The focus of an item. It moves with the item.
  FocusNode focusNodeOf(String id) =>
      _focusNodes.putIfAbsent(id, () => FocusNode(debugLabel: 'Nav $id'));

  /// Vibrates lightly, if the app wants that.
  void tick() {
    if (widget.enableHapticFeedback) unawaited(HapticFeedback.selectionClick());
  }

  /// Handles a tap on [item]. [ticks] is whether another item vibrates.
  void select(SmartNavItem item, {bool ticks = true}) {
    if (!item.enabled) return;
    final changes = item.id != selectedId;
    final index = allItems.indexWhere((other) => other.id == item.id);
    if (changes) {
      _tappedId = item.id;
      if (ticks) tick();
      if (!_isControlled) nav.selectItem(item.id);
    }
    widget.onTap?.call(index);
    widget.onItemSelected?.call(item);
  }

  /// Combines theme, widget and style.
  SmartNavLook resolveLook(BuildContext context) {
    final app = Theme.of(context);
    final theme = SmartNavThemeData.of(context).merge(widget.theme);
    final style = widget.style ?? theme.style ?? SmartNavStyle.liquidGlass;
    final delegate = delegateFor(style);
    final config = widget.config ?? theme.config ?? const SmartNavConfig();
    final spec = delegate.spec(config);
    final motion = widget.motion ?? theme.motion ?? const SmartNavMotion();
    final highContrast =
        theme.highContrast ?? MediaQuery.highContrastOf(context);
    final palette = highContrast
        ? SmartNavPalette.highContrast(app.brightness)
        : theme.applyTo(delegate.palette(app.colorScheme));
    final base = (app.textTheme.labelMedium ?? const TextStyle()).copyWith(
      letterSpacing: 0,
      fontWeight: FontWeight.w500,
    );
    final label = base.merge(theme.labelStyle);
    return SmartNavLook(
      style: style,
      delegate: delegate,
      spec: spec,
      theme: theme,
      config: config,
      glass: widget.glassConfig ?? theme.glass ?? const SmartGlassConfig(),
      palette: palette,
      engine: SmartAnimationEngine(
        animation: widget.animation ?? theme.animation ?? spec.animation,
        motion: motion,
        reduced:
            motion.respectReducedMotion &&
            MediaQuery.disableAnimationsOf(context),
      ),
      highContrast: highContrast,
      labelStyle: label,
      activeLabelStyle: label
          .copyWith(fontWeight: FontWeight.w700)
          .merge(theme.activeLabelStyle),
    );
  }

  /// Starts the animations for the current selection. Returns its position
  /// among [shown], or -1.
  int syncSelection(List<SmartNavItem> shown, SmartNavLook look) {
    final id = selectedId;
    final index = shown.indexWhere((item) => item.id == id);
    animator.update(
      ids: [for (final item in shown) item.id],
      selected: index,
      engine: look.engine,
      lens: look.spec.lens && !look.highContrast,
    );
    _focusNodes.removeWhere((id, node) {
      final gone = !shown.any((item) => item.id == id);
      if (gone) {
        // The old item still uses the node during this frame.
        WidgetsBinding.instance.addPostFrameCallback((_) => node.dispose());
      }
      return gone;
    });
    if (id != _shownId) {
      if (_shownId != null && id != null && id != _tappedId) {
        _announce(shown[index]);
      }
      _shownId = id;
      _tappedId = null;
    }
    return index;
  }

  void _announce(SmartNavItem item) {
    if (!widget.announceSelection || !MediaQuery.supportsAnnounceOf(context)) {
      return;
    }
    final view = View.of(context);
    final direction = Directionality.of(context);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(
        SemanticsService.sendAnnouncement(
          view,
          item.semanticLabel ?? item.label,
          direction,
        ),
      ),
    );
  }

  /// Lets the arrow, Home and End keys move the focus between items.
  Widget withKeyboard({
    required List<SmartNavItem> shown,
    required Axis axis,
    required Widget child,
  }) => FocusTraversalGroup(
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) {
        if (event is KeyUpEvent) return KeyEventResult.ignored;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final enabled = [
          for (final item in shown)
            if (item.enabled) focusNodeOf(item.id),
        ];
        final current = enabled.indexWhere((node) => node.hasFocus);
        if (current < 0) return KeyEventResult.ignored;
        final forward = axis == Axis.vertical
            ? LogicalKeyboardKey.arrowDown
            : rtl
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowRight;
        final back = axis == Axis.vertical
            ? LogicalKeyboardKey.arrowUp
            : rtl
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
        final key = event.logicalKey;
        final next = key == forward
            ? current + 1
            : key == back
            ? current - 1
            : key == LogicalKeyboardKey.home
            ? 0
            : key == LogicalKeyboardKey.end
            ? enabled.length - 1
            : null;
        if (next == null) return KeyEventResult.ignored;
        enabled[next % enabled.length].requestFocus();
        return KeyEventResult.handled;
      },
      child: child,
    ),
  );
}

/// Measures labels, and remembers the result until something changes.
class SmartLabelMeasurer {
  Object? _key;
  List<Size> _sizes = const [];

  /// The size of each label with the bold style.
  List<Size> measure(
    BuildContext context,
    List<SmartNavItem> items,
    SmartNavLook look,
  ) {
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: look.config.maxTextScale);
    final locale = Localizations.maybeLocaleOf(context);
    final base = DefaultTextStyle.of(context).style;
    final style = base.merge(look.activeLabelStyle);
    final direction = Directionality.of(context);
    final key = Object.hash(
      Object.hashAll([
        for (final item in items) (item.label, item.activeLabelStyle),
      ]),
      style,
      scaler,
      locale,
      direction,
    );
    if (key == _key) return _sizes;
    _key = key;
    return _sizes = [
      for (final item in items)
        () {
          final painter = TextPainter(
            text: TextSpan(
              text: item.label,
              style: style.merge(item.activeLabelStyle),
            ),
            textDirection: direction,
            textScaler: scaler,
            locale: locale,
            maxLines: 1,
          )..layout();
          final size = painter.size;
          painter.dispose();
          return size;
        }(),
    ];
  }
}
