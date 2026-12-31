/// The built-in looks of the navigation.
enum SmartNavStyle {
  /// Translucent, blurred glass with highlights. A Flutter approximation.
  ///
  /// Sliding a finger along the bar moves the indicator, and lifting it selects
  /// the item below.
  liquidGlass,

  /// A solid capsule that floats above the page.
  floating,

  /// The selected item grows into a pill with its label.
  pill,

  /// A dark capsule that expands into the items and extra actions.
  dynamicIsland,

  /// A bar with a dip that follows the selected item.
  curved,

  /// A bar with a notch for a centre action.
  notched,

  /// Plain icons and labels with a dot or underline.
  minimal,

  /// The Material 3 look, with a tonal indicator and ripples.
  material3,

  /// A linear, radial or sweep gradient, which can move.
  gradient,

  /// A shop bar with a raised cart button.
  ecommerce,

  /// A dark bar with glowing lines.
  neon,

  /// A bar and an indicator that change shape between items.
  morphing,

  /// A plain base for your own builders. See `SmartNavBuilders`.
  custom,
}

/// How the selection moves from one item to another.
enum SmartNavAnimation {
  /// No motion.
  none,

  /// The indicator moves like a spring.
  spring,

  /// The indicator stretches while it moves.
  elastic,

  /// The indicator and icon bounce at the end.
  bounce,

  /// The selected icon grows.
  scale,

  /// The indicator slides at an even pace.
  slide,

  /// The indicator fades out and in.
  fade,

  /// The indicator shrinks to a drop and grows back.
  morph,

  /// The front of the indicator runs ahead of its back.
  liquid,

  /// A ring spreads from the selected item.
  ripple,

  /// The selected icon turns once.
  rotate,

  /// The selected icon rises.
  floating,

  /// A light appears behind the selected icon.
  glow,

  /// The selected item becomes wider.
  expand,

  /// The other items shrink and hide their labels.
  collapse,

  /// The indicator follows a finger or mouse pointer.
  magnetic,

  /// The items move one after the other.
  staggered,
}

/// What happens when the selection changes during an animation.
enum SmartNavInterruption {
  /// Continue from the current place and speed.
  blend,

  /// Jump to the end of the running animation, then start the next.
  restart,

  /// Finish the running animation, then move to the newest item.
  finish,
}

/// How much work the glass does.
enum SmartGlassQuality {
  /// Chosen from the platform, and lowered when frames take too long.
  auto,

  /// No blur: a nearly opaque surface.
  low,

  /// Blur and painted highlights.
  medium,

  /// Blur, highlights and a fragment shader for the light on the surface.
  high,
}

/// When labels show.
enum SmartNavLabelBehavior {
  /// Every item shows its label.
  always,

  /// Only the selected item shows its label.
  selectedOnly,

  /// No labels. They stay available to screen readers and as tooltips.
  never,
}

/// The mark of the minimal style.
enum SmartMinimalIndicator {
  /// A dot under the selected item.
  dot,

  /// A line under the selected item.
  underline,

  /// No mark, only colour.
  none,
}

/// Where the centre action sits.
enum SmartNavActionPosition {
  /// Before the first item.
  start,

  /// Between the items.
  center,

  /// After the last item.
  end,
}

/// The kinds of badge.
enum SmartBadgeType {
  /// A number.
  count,

  /// A dot.
  dot,

  /// A short text.
  text,

  /// An icon.
  icon,

  /// Your own widget.
  custom,

  /// A ring that fills up.
  progress,
}

/// The layouts of `SmartAdaptiveNavigation`.
enum SmartNavLayoutType {
  /// A bar at the bottom edge.
  bottomBar,

  /// A bar that floats above the bottom edge.
  floatingBar,

  /// A narrow rail at the side.
  rail,

  /// A wide rail with labels next to the icons.
  extendedRail,
}
