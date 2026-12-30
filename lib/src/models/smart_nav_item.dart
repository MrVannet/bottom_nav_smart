import 'package:flutter/widgets.dart';

import '../builders/smart_nav_builders.dart';
import '../core/enums.dart';
import 'smart_badge_config.dart';

/// One destination of the navigation.
@immutable
class SmartNavItem {
  /// Creates an item. Give either [icon] or [iconWidget].
  const SmartNavItem({
    required this.id,
    required this.label,
    this.icon,
    this.activeIcon,
    this.iconWidget,
    this.activeIconWidget,
    this.tooltip,
    this.semanticLabel,
    this.badgeCount = 0,
    this.badge,
    this.enabled = true,
    this.visible = true,
    this.color,
    this.activeColor,
    this.labelStyle,
    this.activeLabelStyle,
    this.onLongPress,
    this.animation,
    this.builder,
  }) : assert(
         icon != null || iconWidget != null || builder != null,
         'Give the item an icon, an iconWidget or a builder.',
       );

  /// Reads an item from decoded JSON, such as the answer of an API.
  ///
  /// The keys are `id`, `label`, `icon`, `activeIcon`, `tooltip`,
  /// `semanticLabel`, `badgeCount`, `enabled` and `visible`. [iconFor] turns
  /// the icon names into icons. Only `id` is required; a [FormatException] is
  /// thrown without it.
  factory SmartNavItem.fromMap(
    Map<String, Object?> map, {
    required IconData Function(String? name) iconFor,
  }) {
    final id = map['id'];
    if (id == null || '$id'.isEmpty) {
      throw FormatException('A navigation item needs an id', map);
    }
    String? text(String key) => map[key]?.toString();
    final active = text('activeIcon');
    final count = map['badgeCount'];
    return SmartNavItem(
      id: '$id',
      label: text('label') ?? '$id',
      icon: iconFor(text('icon')),
      activeIcon: active == null ? null : iconFor(active),
      tooltip: text('tooltip'),
      semanticLabel: text('semanticLabel'),
      badgeCount: count is num
          ? count.toInt()
          : int.tryParse('${count ?? 0}') ?? 0,
      enabled: map['enabled'] != false,
      visible: map['visible'] != false,
    );
  }

  /// Identifies the item when items are added, removed or moved. Unique.
  final String id;

  /// The label.
  final String label;

  /// The icon.
  final IconData? icon;

  /// The icon while selected. Defaults to [icon].
  final IconData? activeIcon;

  /// A widget instead of [icon], such as an SVG or Lottie widget.
  ///
  /// It gets its colour and size from the surrounding [IconTheme].
  final Widget? iconWidget;

  /// A widget instead of [activeIcon].
  final Widget? activeIconWidget;

  /// Shown on hover and on a long press. Defaults to [label] when labels are
  /// not always visible.
  final String? tooltip;

  /// What screen readers say instead of [label].
  final String? semanticLabel;

  /// The number on the badge. Zero hides it.
  final int badgeCount;

  /// A badge with more options. Used instead of [badgeCount].
  final SmartBadgeConfig? badge;

  /// Whether the item can be selected.
  final bool enabled;

  /// Whether the item shows.
  final bool visible;

  /// The colour while not selected.
  final Color? color;

  /// The colour while selected.
  final Color? activeColor;

  /// Changes to the label style.
  final TextStyle? labelStyle;

  /// Changes to the label style while selected.
  final TextStyle? activeLabelStyle;

  /// Called on a long press. It replaces the tooltip on touch screens.
  final VoidCallback? onLongPress;

  /// The motion of this icon. Defaults to the animation of the navigation.
  final SmartNavAnimation? animation;

  /// Builds the inside of this item.
  final SmartNavItemBuilder? builder;

  /// The badge to draw: [badge], or one made from [badgeCount].
  SmartBadgeConfig get effectiveBadge =>
      badge ?? SmartBadgeConfig(count: badgeCount);

  /// A copy with other values. Null keeps the current value.
  SmartNavItem copyWith({
    String? label,
    IconData? icon,
    IconData? activeIcon,
    Widget? iconWidget,
    Widget? activeIconWidget,
    String? tooltip,
    String? semanticLabel,
    int? badgeCount,
    SmartBadgeConfig? badge,
    bool? enabled,
    bool? visible,
    Color? color,
    Color? activeColor,
    TextStyle? labelStyle,
    TextStyle? activeLabelStyle,
    VoidCallback? onLongPress,
    SmartNavAnimation? animation,
    SmartNavItemBuilder? builder,
  }) => SmartNavItem(
    id: id,
    label: label ?? this.label,
    icon: icon ?? this.icon,
    activeIcon: activeIcon ?? this.activeIcon,
    iconWidget: iconWidget ?? this.iconWidget,
    activeIconWidget: activeIconWidget ?? this.activeIconWidget,
    tooltip: tooltip ?? this.tooltip,
    semanticLabel: semanticLabel ?? this.semanticLabel,
    badgeCount: badgeCount ?? this.badgeCount,
    badge: badge ?? this.badge,
    enabled: enabled ?? this.enabled,
    visible: visible ?? this.visible,
    color: color ?? this.color,
    activeColor: activeColor ?? this.activeColor,
    labelStyle: labelStyle ?? this.labelStyle,
    activeLabelStyle: activeLabelStyle ?? this.activeLabelStyle,
    onLongPress: onLongPress ?? this.onLongPress,
    animation: animation ?? this.animation,
    builder: builder ?? this.builder,
  );

  /// This item with another number on its badge.
  SmartNavItem withBadgeCount(int count) =>
      copyWith(badgeCount: count, badge: badge?.withCount(count));
}

/// An extra action, such as the centre button or an action of the island.
@immutable
class SmartNavAction {
  /// Creates an action. Give either [icon] or [child].
  const SmartNavAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.child,
    this.active = false,
    this.backgroundColor,
    this.foregroundColor,
  }) : assert(icon != null || child != null, 'Give the action an icon.');

  /// The tooltip and the name for screen readers.
  final String label;

  /// Called on a tap. Null disables the action.
  final VoidCallback? onPressed;

  /// The icon.
  final IconData? icon;

  /// A widget instead of [icon].
  final Widget? child;

  /// Turns the centre button by 45 degrees, so that a plus becomes a cross.
  final bool active;

  /// The fill of the button.
  final Color? backgroundColor;

  /// The colour of the icon.
  final Color? foregroundColor;
}
