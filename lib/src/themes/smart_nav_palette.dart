import 'package:material_ui/material_ui.dart';

/// The colours of the navigation, with nothing left open.
@immutable
class SmartNavPalette {
  /// Creates a palette.
  const SmartNavPalette({
    required this.background,
    required this.active,
    required this.inactive,
    required this.indicator,
    required this.onIndicator,
    required this.border,
    required this.shadow,
    required this.badge,
    required this.onBadge,
    required this.focus,
  });

  /// The usual colours for [scheme].
  factory SmartNavPalette.of(ColorScheme scheme) => SmartNavPalette(
    background: scheme.surfaceContainer,
    active: scheme.primary,
    inactive: scheme.onSurfaceVariant,
    indicator: scheme.secondaryContainer,
    onIndicator: scheme.onSecondaryContainer,
    border: scheme.outlineVariant,
    shadow: scheme.shadow,
    badge: scheme.error,
    onBadge: scheme.onError,
    focus: scheme.primary,
  );

  /// Black on white, or white on black, with a solid indicator.
  factory SmartNavPalette.highContrast(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final back = dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
    final front = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    return SmartNavPalette(
      background: back,
      active: front,
      inactive: front,
      indicator: front,
      onIndicator: back,
      border: front,
      shadow: const Color(0x00000000),
      badge: dark ? const Color(0xFFFFB4AB) : const Color(0xFF8C0009),
      onBadge: back,
      focus: dark ? const Color(0xFFFFD54F) : const Color(0xFF0037B3),
    );
  }

  /// The surface.
  final Color background;

  /// The selected label, and the selected icon when it is not on the
  /// indicator.
  final Color active;

  /// The other icons and labels.
  final Color inactive;

  /// The indicator.
  final Color indicator;

  /// Icons and labels on the indicator.
  final Color onIndicator;

  /// Lines.
  final Color border;

  /// The shadow, before its opacity is applied.
  final Color shadow;

  /// The badge.
  final Color badge;

  /// Text on the badge.
  final Color onBadge;

  /// The ring around the item with the keyboard focus.
  final Color focus;

  /// A copy with other values.
  SmartNavPalette copyWith({
    Color? background,
    Color? active,
    Color? inactive,
    Color? indicator,
    Color? onIndicator,
    Color? border,
    Color? shadow,
    Color? badge,
    Color? onBadge,
    Color? focus,
  }) => SmartNavPalette(
    background: background ?? this.background,
    active: active ?? this.active,
    inactive: inactive ?? this.inactive,
    indicator: indicator ?? this.indicator,
    onIndicator: onIndicator ?? this.onIndicator,
    border: border ?? this.border,
    shadow: shadow ?? this.shadow,
    badge: badge ?? this.badge,
    onBadge: onBadge ?? this.onBadge,
    focus: focus ?? this.focus,
  );
}
