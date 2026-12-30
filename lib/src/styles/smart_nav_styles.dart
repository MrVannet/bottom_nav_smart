import '../core/enums.dart';
import 'curved/curved_style.dart';
import 'custom/custom_style.dart';
import 'dynamic_island/dynamic_island_style.dart';
import 'ecommerce/ecommerce_style.dart';
import 'floating/floating_style.dart';
import 'gradient/gradient_style.dart';
import 'liquid_glass/liquid_glass_style.dart';
import 'material/material_style.dart';
import 'minimal/minimal_style.dart';
import 'morphing/morphing_style.dart';
import 'neon/neon_style.dart';
import 'notched/notched_style.dart';
import 'pill/pill_style.dart';
import 'smart_nav_style_delegate.dart';

/// The delegate that draws [style].
SmartNavStyleDelegate delegateFor(SmartNavStyle style) => switch (style) {
  SmartNavStyle.liquidGlass => const LiquidGlassStyle(),
  SmartNavStyle.floating => const FloatingStyle(),
  SmartNavStyle.pill => const PillStyle(),
  SmartNavStyle.dynamicIsland => const DynamicIslandStyle(),
  SmartNavStyle.curved => const CurvedStyle(),
  SmartNavStyle.notched => const NotchedStyle(),
  SmartNavStyle.minimal => const MinimalStyle(),
  SmartNavStyle.material3 => const MaterialStyle(),
  SmartNavStyle.gradient => const GradientStyle(),
  SmartNavStyle.ecommerce => const EcommerceStyle(),
  SmartNavStyle.neon => const NeonStyle(),
  SmartNavStyle.morphing => const MorphingStyle(),
  SmartNavStyle.custom => const CustomStyle(),
};
