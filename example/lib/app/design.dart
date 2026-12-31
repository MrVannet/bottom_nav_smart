import 'package:material_ui/material_ui.dart';

/// The design tokens of the showcase.
abstract final class Gaps {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 16.0;
  static const l = 24.0;
  static const xl = 40.0;
}

const cardRadius = 24.0;
const maxPageWidth = 760.0;

const seeds = <String, Color>{
  'Indigo': Color(0xFF4F46E5),
  'Teal': Color(0xFF0D9488),
  'Rose': Color(0xFFE11D48),
  'Amber': Color(0xFFD97706),
  'Sky': Color(0xFF0284C7),
};

ThemeData buildTheme(Color seed, Brightness brightness, {String? fontFamily}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
  );
  final base = ThemeData(
    colorScheme: scheme,
    fontFamily: fontFamily,
    fontFamilyFallback: const ['NotoSansKhmer'],
  );
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1,
        height: 1.05,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardRadius),
      ),
    ),
  );
}

/// The bright gradient behind the previews.
LinearGradient heroGradient(ColorScheme scheme) {
  final hue = HSLColor.fromColor(scheme.primary).hue;
  final dark = scheme.brightness == Brightness.dark;
  Color at(double shift) => HSLColor.fromAHSL(
    1,
    (hue + shift) % 360,
    0.78,
    dark ? 0.34 : 0.68,
  ).toColor();
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [at(-30), at(30), at(80)],
  );
}
