import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../models/smart_glass_config.dart';
import '../models/smart_nav_config.dart';
import '../models/smart_nav_motion.dart';
import 'smart_nav_palette.dart';

/// The theme of the navigation widgets.
///
/// Everything is optional. What is null comes from, in this order: the
/// `theme` of the widget, [SmartNavTheme], this extension in
/// [ThemeData.extensions], and the style with the colours of the app. Without
/// any settings the navigation therefore follows light and dark mode and
/// Material 3 dynamic colours.
@immutable
class SmartNavThemeData extends ThemeExtension<SmartNavThemeData> {
  /// Creates a theme.
  const SmartNavThemeData({
    this.style,
    this.animation,
    this.motion,
    this.glass,
    this.config,
    this.backgroundColor,
    this.activeColor,
    this.inactiveColor,
    this.indicatorColor,
    this.onIndicatorColor,
    this.borderColor,
    this.shadowColor,
    this.badgeColor,
    this.onBadgeColor,
    this.focusColor,
    this.labelStyle,
    this.activeLabelStyle,
    this.highContrast,
  });

  /// Fixed light colours made from [seed], also when the app is dark.
  factory SmartNavThemeData.light({
    Color seed = const Color(0xFF4F46E5),
    SmartNavStyle? style,
  }) => SmartNavThemeData.fromColorScheme(
    ColorScheme.fromSeed(seedColor: seed),
    style: style,
  );

  /// Fixed dark colours made from [seed], also when the app is light.
  factory SmartNavThemeData.dark({
    Color seed = const Color(0xFF4F46E5),
    SmartNavStyle? style,
  }) => SmartNavThemeData.fromColorScheme(
    ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
    style: style,
  );

  /// The colours of [scheme], such as one from the wallpaper of the device.
  factory SmartNavThemeData.fromColorScheme(
    ColorScheme scheme, {
    SmartNavStyle? style,
  }) {
    final palette = SmartNavPalette.of(scheme);
    return SmartNavThemeData(
      style: style,
      backgroundColor: palette.background,
      activeColor: palette.active,
      inactiveColor: palette.inactive,
      indicatorColor: palette.indicator,
      onIndicatorColor: palette.onIndicator,
      borderColor: palette.border,
      shadowColor: palette.shadow,
      badgeColor: palette.badge,
      onBadgeColor: palette.onBadge,
      focusColor: palette.focus,
    );
  }

  /// The glass style with [glass].
  const SmartNavThemeData.glass([
    SmartGlassConfig this.glass = const SmartGlassConfig(),
  ]) : style = SmartNavStyle.liquidGlass,
       animation = null,
       motion = null,
       config = null,
       backgroundColor = null,
       activeColor = null,
       inactiveColor = null,
       indicatorColor = null,
       onIndicatorColor = null,
       borderColor = null,
       shadowColor = null,
       badgeColor = null,
       onBadgeColor = null,
       focusColor = null,
       labelStyle = null,
       activeLabelStyle = null,
       highContrast = null;

  /// The gradient style with [background].
  factory SmartNavThemeData.gradient(
    Gradient background, {
    Gradient? indicator,
    Color foreground = Colors.white,
  }) => SmartNavThemeData(
    style: SmartNavStyle.gradient,
    config: SmartNavConfig(
      gradient: SmartGradientConfig(
        background: background,
        indicator: indicator,
      ),
    ),
    activeColor: foreground,
    inactiveColor: foreground,
    onIndicatorColor: foreground,
  );

  /// The strongest contrast, whatever the system setting is.
  const SmartNavThemeData.highContrast({SmartNavStyle? style})
    : this(style: style, highContrast: true);

  /// The default style.
  final SmartNavStyle? style;

  /// The default animation.
  final SmartNavAnimation? animation;

  /// Timing and strength of the animations.
  final SmartNavMotion? motion;

  /// The look of the glass.
  final SmartGlassConfig? glass;

  /// Sizes and the options of each style.
  final SmartNavConfig? config;

  /// The surface.
  final Color? backgroundColor;

  /// The selected icon and label.
  final Color? activeColor;

  /// The other icons and labels.
  final Color? inactiveColor;

  /// The indicator.
  final Color? indicatorColor;

  /// Icons and labels on the indicator.
  final Color? onIndicatorColor;

  /// Lines.
  final Color? borderColor;

  /// The shadow.
  final Color? shadowColor;

  /// The badge.
  final Color? badgeColor;

  /// Text on the badge.
  final Color? onBadgeColor;

  /// The ring around the item with the keyboard focus.
  final Color? focusColor;

  /// Changes to the labels.
  final TextStyle? labelStyle;

  /// Changes to the selected label.
  final TextStyle? activeLabelStyle;

  /// Whether to use the strongest contrast. Null follows the system.
  final bool? highContrast;

  /// The theme for [context], with the closest settings first.
  static SmartNavThemeData of(BuildContext context) {
    final app = Theme.of(context).extension<SmartNavThemeData>();
    final local = context
        .dependOnInheritedWidgetOfExactType<SmartNavTheme>()
        ?.data;
    return (app ?? const SmartNavThemeData()).merge(local);
  }

  /// This theme, with everything that [other] sets.
  SmartNavThemeData merge(SmartNavThemeData? other) => other == null
      ? this
      : copyWith(
          style: other.style,
          animation: other.animation,
          motion: other.motion,
          glass: other.glass,
          config: other.config,
          backgroundColor: other.backgroundColor,
          activeColor: other.activeColor,
          inactiveColor: other.inactiveColor,
          indicatorColor: other.indicatorColor,
          onIndicatorColor: other.onIndicatorColor,
          borderColor: other.borderColor,
          shadowColor: other.shadowColor,
          badgeColor: other.badgeColor,
          onBadgeColor: other.onBadgeColor,
          focusColor: other.focusColor,
          labelStyle: labelStyle?.merge(other.labelStyle) ?? other.labelStyle,
          activeLabelStyle:
              activeLabelStyle?.merge(other.activeLabelStyle) ??
              other.activeLabelStyle,
          highContrast: other.highContrast,
        );

  /// Puts the colours of this theme over [base].
  SmartNavPalette applyTo(SmartNavPalette base) => base.copyWith(
    background: backgroundColor,
    active: activeColor,
    inactive: inactiveColor,
    indicator: indicatorColor,
    onIndicator: onIndicatorColor,
    border: borderColor,
    shadow: shadowColor,
    badge: badgeColor,
    onBadge: onBadgeColor,
    focus: focusColor,
  );

  @override
  SmartNavThemeData copyWith({
    SmartNavStyle? style,
    SmartNavAnimation? animation,
    SmartNavMotion? motion,
    SmartGlassConfig? glass,
    SmartNavConfig? config,
    Color? backgroundColor,
    Color? activeColor,
    Color? inactiveColor,
    Color? indicatorColor,
    Color? onIndicatorColor,
    Color? borderColor,
    Color? shadowColor,
    Color? badgeColor,
    Color? onBadgeColor,
    Color? focusColor,
    TextStyle? labelStyle,
    TextStyle? activeLabelStyle,
    bool? highContrast,
  }) => SmartNavThemeData(
    style: style ?? this.style,
    animation: animation ?? this.animation,
    motion: motion ?? this.motion,
    glass: glass ?? this.glass,
    config: config ?? this.config,
    backgroundColor: backgroundColor ?? this.backgroundColor,
    activeColor: activeColor ?? this.activeColor,
    inactiveColor: inactiveColor ?? this.inactiveColor,
    indicatorColor: indicatorColor ?? this.indicatorColor,
    onIndicatorColor: onIndicatorColor ?? this.onIndicatorColor,
    borderColor: borderColor ?? this.borderColor,
    shadowColor: shadowColor ?? this.shadowColor,
    badgeColor: badgeColor ?? this.badgeColor,
    onBadgeColor: onBadgeColor ?? this.onBadgeColor,
    focusColor: focusColor ?? this.focusColor,
    labelStyle: labelStyle ?? this.labelStyle,
    activeLabelStyle: activeLabelStyle ?? this.activeLabelStyle,
    highContrast: highContrast ?? this.highContrast,
  );

  @override
  SmartNavThemeData lerp(SmartNavThemeData? other, double t) {
    if (other == null || t == 0) return this;
    if (t == 1) return other;
    final near = t < 0.5 ? this : other;
    return SmartNavThemeData(
      style: near.style,
      animation: near.animation,
      motion: near.motion,
      glass: glass == null || other.glass == null
          ? near.glass
          : SmartGlassConfig.lerp(glass!, other.glass!, t),
      config: near.config,
      backgroundColor: _color(backgroundColor, other.backgroundColor, t),
      activeColor: _color(activeColor, other.activeColor, t),
      inactiveColor: _color(inactiveColor, other.inactiveColor, t),
      indicatorColor: _color(indicatorColor, other.indicatorColor, t),
      onIndicatorColor: _color(onIndicatorColor, other.onIndicatorColor, t),
      borderColor: _color(borderColor, other.borderColor, t),
      shadowColor: _color(shadowColor, other.shadowColor, t),
      badgeColor: _color(badgeColor, other.badgeColor, t),
      onBadgeColor: _color(onBadgeColor, other.onBadgeColor, t),
      focusColor: _color(focusColor, other.focusColor, t),
      labelStyle: near.labelStyle,
      activeLabelStyle: near.activeLabelStyle,
      highContrast: near.highContrast,
    );
  }

  /// A colour that one side leaves open must not fade to transparent.
  static Color? _color(Color? a, Color? b, double t) =>
      a == null || b == null ? (t < 0.5 ? a : b) : Color.lerp(a, b, t);
}

/// Sets the navigation theme for the widgets below it.
class SmartNavTheme extends InheritedTheme {
  /// Creates a theme.
  const SmartNavTheme({super.key, required this.data, required super.child});

  /// The theme.
  final SmartNavThemeData data;

  @override
  bool updateShouldNotify(SmartNavTheme oldWidget) => data != oldWidget.data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      SmartNavTheme(data: data, child: child);
}
