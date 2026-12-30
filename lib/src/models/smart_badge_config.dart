import 'package:flutter/widgets.dart';

import '../core/enums.dart';

/// The content and look of a badge.
@immutable
class SmartBadgeConfig {
  /// A badge with a number. It is hidden at zero unless [showZero] is true.
  const SmartBadgeConfig({
    int this.count = 0,
    this.maxCount = 99,
    this.showZero = false,
    this.animated = true,
    this.visible = true,
    this.backgroundColor,
    this.foregroundColor,
    this.size = 16,
    this.textStyle,
    this.alignment = AlignmentDirectional.topEnd,
    this.offset = Offset.zero,
    this.semanticLabel,
  }) : type = SmartBadgeType.count,
       text = null,
       icon = null,
       child = null,
       progress = null;

  /// A dot. Set [semanticLabel], so that screen readers can describe it.
  const SmartBadgeConfig.dot({
    this.animated = true,
    this.visible = true,
    this.backgroundColor,
    this.size = 8,
    this.alignment = AlignmentDirectional.topEnd,
    this.offset = Offset.zero,
    this.semanticLabel,
  }) : type = SmartBadgeType.dot,
       count = null,
       maxCount = 99,
       showZero = false,
       foregroundColor = null,
       textStyle = null,
       text = null,
       icon = null,
       child = null,
       progress = null;

  /// A badge with a short text, such as "New".
  const SmartBadgeConfig.text(
    String this.text, {
    this.animated = true,
    this.visible = true,
    this.backgroundColor,
    this.foregroundColor,
    this.size = 16,
    this.textStyle,
    this.alignment = AlignmentDirectional.topEnd,
    this.offset = Offset.zero,
    this.semanticLabel,
  }) : type = SmartBadgeType.text,
       count = null,
       maxCount = 99,
       showZero = false,
       icon = null,
       child = null,
       progress = null;

  /// A badge with an icon.
  const SmartBadgeConfig.icon(
    IconData this.icon, {
    this.animated = true,
    this.visible = true,
    this.backgroundColor,
    this.foregroundColor,
    this.size = 16,
    this.alignment = AlignmentDirectional.topEnd,
    this.offset = Offset.zero,
    this.semanticLabel,
  }) : type = SmartBadgeType.icon,
       count = null,
       maxCount = 99,
       showZero = false,
       textStyle = null,
       text = null,
       child = null,
       progress = null;

  /// A badge that shows [child] as it is.
  const SmartBadgeConfig.custom({
    required Widget this.child,
    this.animated = true,
    this.visible = true,
    this.size = 16,
    this.alignment = AlignmentDirectional.topEnd,
    this.offset = Offset.zero,
    this.semanticLabel,
  }) : type = SmartBadgeType.custom,
       count = null,
       maxCount = 99,
       showZero = false,
       backgroundColor = null,
       foregroundColor = null,
       textStyle = null,
       text = null,
       icon = null,
       progress = null;

  /// A ring that is filled up to [progress], from 0 to 1.
  const SmartBadgeConfig.progress(
    double this.progress, {
    this.animated = true,
    this.visible = true,
    this.backgroundColor,
    this.foregroundColor,
    this.size = 14,
    this.alignment = AlignmentDirectional.topEnd,
    this.offset = Offset.zero,
    this.semanticLabel,
  }) : type = SmartBadgeType.progress,
       count = null,
       maxCount = 99,
       showZero = false,
       textStyle = null,
       text = null,
       icon = null,
       child = null;

  /// The kind of badge.
  final SmartBadgeType type;

  /// The number of a count badge.
  final int? count;

  /// Larger numbers show as this number and a plus sign.
  final int maxCount;

  /// Whether a count of zero shows.
  final bool showZero;

  /// The text of a text badge.
  final String? text;

  /// The icon of an icon badge.
  final IconData? icon;

  /// The widget of a custom badge.
  final Widget? child;

  /// How full the ring of a progress badge is, from 0 to 1.
  final double? progress;

  /// Whether changes are animated.
  final bool animated;

  /// Whether the badge shows.
  final bool visible;

  /// The fill. Defaults to the badge colour of the theme.
  final Color? backgroundColor;

  /// The text, icon or ring colour.
  final Color? foregroundColor;

  /// The height, before the text size of the system is applied.
  final double size;

  /// Changes to the text style.
  final TextStyle? textStyle;

  /// The corner of the icon that the badge is centred on.
  final AlignmentGeometry alignment;

  /// A distance from that corner. The x axis is mirrored right to left.
  final Offset offset;

  /// What screen readers say. Defaults to the number or text.
  final String? semanticLabel;

  /// Whether there is something to show.
  bool get isShown =>
      visible && (type != SmartBadgeType.count || showZero || (count ?? 0) > 0);

  /// The text on the badge, or null for badges without text.
  String? get displayText => switch (type) {
    SmartBadgeType.count => count! > maxCount ? '$maxCount+' : '$count',
    SmartBadgeType.text => text,
    _ => null,
  };

  /// What screen readers say, or null when nothing describes the badge.
  String? get effectiveSemanticLabel =>
      semanticLabel ??
      (type == SmartBadgeType.progress
          ? '${(progress!.clamp(0, 1) * 100).round()}%'
          : displayText);

  /// This look as a count badge with another [count].
  SmartBadgeConfig withCount(int count) => SmartBadgeConfig(
    count: count,
    maxCount: maxCount,
    showZero: showZero,
    animated: animated,
    visible: visible,
    backgroundColor: backgroundColor,
    foregroundColor: foregroundColor,
    size: type == SmartBadgeType.count ? size : 16,
    textStyle: textStyle,
    alignment: alignment,
    offset: offset,
  );
}
