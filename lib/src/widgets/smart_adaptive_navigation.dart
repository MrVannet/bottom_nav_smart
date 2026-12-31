import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../core/smart_nav_state.dart';
import '../models/smart_nav_item.dart';
import '../models/smart_nav_scroll_behavior.dart';
import '../responsive/smart_nav_breakpoints.dart';
import 'smart_bottom_navigation_bar.dart';
import 'smart_navigation_rail.dart';

/// A page with navigation that fits the window: a bar on phones, a rail on
/// tablets, foldables and desktops.
///
/// The state of [body] is kept when the layout changes.
class SmartAdaptiveNavigation extends SmartNavWidget {
  /// Creates a page.
  const SmartAdaptiveNavigation({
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
    required this.body,
    this.breakpoints = const SmartNavBreakpoints(),
    this.layoutFor,
    this.appBar,
    this.centerAction,
    this.scrollController,
    this.scrollBehavior = const SmartNavScrollBehavior(),
    this.railLeading,
    this.railTrailing,
    this.extendBody = true,
    this.backgroundColor,
  });

  /// The page.
  final Widget body;

  /// When the layout changes.
  final SmartNavBreakpoints breakpoints;

  /// Chooses the layout yourself. Return null to use [breakpoints].
  final SmartNavLayoutType? Function(BuildContext context, Size size)?
  layoutFor;

  /// The app bar.
  final PreferredSizeWidget? appBar;

  /// The centre action of the bar. Rails show it above the items.
  final SmartNavAction? centerAction;

  /// See [SmartBottomNavigationBar.scrollController].
  final ScrollController? scrollController;

  /// See [SmartBottomNavigationBar.scrollBehavior].
  final SmartNavScrollBehavior scrollBehavior;

  /// Shown above the items of a rail.
  final Widget? railLeading;

  /// Shown at the bottom of a rail.
  final Widget? railTrailing;

  /// Whether the page continues behind the bar.
  final bool extendBody;

  /// The colour behind the page.
  final Color? backgroundColor;

  @override
  State<SmartAdaptiveNavigation> createState() =>
      _SmartAdaptiveNavigationState();
}

class _SmartAdaptiveNavigationState extends State<SmartAdaptiveNavigation>
    with
        TickerProviderStateMixin<SmartAdaptiveNavigation>,
        SmartNavStateMixin<SmartAdaptiveNavigation> {
  final _bodyKey = GlobalKey();

  // Bar and rail share this controller, so that a selection which the widget
  // owns itself is kept when the layout changes.
  bool get _isControlled =>
      widget.currentIndex != null || widget.currentId != null;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      final layout =
          widget.layoutFor?.call(context, size) ??
          widget.breakpoints.layoutFor(size);
      final body = KeyedSubtree(key: _bodyKey, child: widget.body);
      final isRail =
          layout == SmartNavLayoutType.rail ||
          layout == SmartNavLayoutType.extendedRail;
      return Scaffold(
        appBar: widget.appBar,
        extendBody: widget.extendBody,
        backgroundColor: widget.backgroundColor,
        body: isRail
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _rail(layout == SmartNavLayoutType.extendedRail),
                  Expanded(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeLeft:
                          Directionality.of(context) == TextDirection.ltr,
                      removeRight:
                          Directionality.of(context) == TextDirection.rtl,
                      child: body,
                    ),
                  ),
                ],
              )
            : body,
        bottomNavigationBar: isRail
            ? null
            : _bar(layout == SmartNavLayoutType.floatingBar),
      );
    },
  );

  Widget _bar(bool floating) => SmartBottomNavigationBar(
    items: nav.ownsItems ? const [] : widget.items,
    currentIndex: widget.currentIndex,
    currentId: widget.currentId,
    controller: _isControlled ? null : nav,
    onTap: widget.onTap,
    onItemSelected: widget.onItemSelected,
    style: widget.style,
    animation: widget.animation,
    motion: widget.motion,
    theme: widget.theme,
    config: widget.config,
    glassConfig: widget.glassConfig,
    builders: widget.builders,
    enableHapticFeedback: widget.enableHapticFeedback,
    announceSelection: widget.announceSelection,
    floating: floating ? true : null,
    centerAction: widget.centerAction,
    scrollController: widget.scrollController,
    scrollBehavior: widget.scrollBehavior,
  );

  Widget _rail(bool extended) => SmartNavigationRail(
    items: nav.ownsItems ? const [] : widget.items,
    currentIndex: widget.currentIndex,
    currentId: widget.currentId,
    controller: _isControlled ? null : nav,
    onTap: widget.onTap,
    onItemSelected: widget.onItemSelected,
    style: widget.style,
    animation: widget.animation,
    motion: widget.motion,
    theme: widget.theme,
    config: widget.config,
    glassConfig: widget.glassConfig,
    builders: widget.builders,
    enableHapticFeedback: widget.enableHapticFeedback,
    announceSelection: widget.announceSelection,
    extended: extended,
    leading: _railLeading(extended),
    trailing: widget.railTrailing,
  );

  Widget? _railLeading(bool extended) {
    final action = widget.centerAction;
    if (action == null) return widget.railLeading;
    final icon = action.child ?? Icon(action.icon);
    return Column(
      children: [
        if (widget.railLeading != null) ...[
          widget.railLeading!,
          const SizedBox(height: 12),
        ],
        if (extended)
          FloatingActionButton.extended(
            heroTag: null,
            elevation: 0,
            onPressed: action.onPressed,
            icon: icon,
            label: Text(action.label),
          )
        else
          FloatingActionButton(
            heroTag: null,
            elevation: 0,
            onPressed: action.onPressed,
            tooltip: action.label,
            child: icon,
          ),
      ],
    );
  }
}
