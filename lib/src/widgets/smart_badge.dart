import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../models/smart_badge_config.dart';

/// Shows a badge on the corner of [child].
class SmartBadge extends StatelessWidget {
  /// Creates a badge.
  const SmartBadge({
    super.key,
    required this.config,
    required this.child,
    this.backgroundColor,
    this.foregroundColor,
    this.builder,
  });

  /// The content and look.
  final SmartBadgeConfig config;

  /// What the badge is on.
  final Widget child;

  /// The fill, unless [config] sets one. Defaults to the error colour.
  final Color? backgroundColor;

  /// The colour of the content, unless [config] sets one.
  final Color? foregroundColor;

  /// Builds the badge instead of the built-in look.
  final WidgetBuilder? builder;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context) || !config.animated;
    final duration = still ? Duration.zero : const Duration(milliseconds: 320);
    final direction = Directionality.of(context);
    final corner = config.alignment.resolve(direction);
    final flip = direction == TextDirection.rtl ? -1.0 : 1.0;
    final badge = config.isShown
        ? KeyedSubtree(
            key: ValueKey((config.type, config.displayText, config.icon)),
            child: builder?.call(context) ?? _content(context, duration),
          )
        : const SizedBox.shrink();
    return Semantics(
      label: config.isShown ? config.effectiveSemanticLabel : null,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          Positioned.fill(
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: OverflowBox(
                  alignment: corner,
                  minWidth: 0,
                  minHeight: 0,
                  maxWidth: double.infinity,
                  maxHeight: double.infinity,
                  child: Transform.translate(
                    offset: Offset(config.offset.dx * flip, config.offset.dy),
                    child: FractionalTranslation(
                      translation: Offset(corner.x * 0.55, corner.y * 0.4),
                      child: AnimatedSwitcher(
                        duration: duration,
                        switchInCurve: Curves.easeOutBack,
                        switchOutCurve: Curves.easeIn,
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(scale: animation, child: child),
                        child: badge,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, Duration duration) {
    final scheme = Theme.of(context).colorScheme;
    final fill = config.backgroundColor ?? backgroundColor ?? scheme.error;
    final front = config.foregroundColor ?? foregroundColor ?? scheme.onError;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5);
    final size = scaler.scale(config.size);
    switch (config.type) {
      case SmartBadgeType.dot:
        return DecoratedBox(
          decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
          child: SizedBox.square(dimension: config.size),
        );
      case SmartBadgeType.custom:
        return config.child!;
      case SmartBadgeType.icon:
        return DecoratedBox(
          decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
          child: SizedBox.square(
            dimension: config.size,
            child: Icon(config.icon, size: config.size * 0.7, color: front),
          ),
        );
      case SmartBadgeType.progress:
        return TweenAnimationBuilder<double>(
          tween: Tween(end: config.progress!.clamp(0.0, 1.0)),
          duration: duration,
          builder: (context, value, _) => SizedBox.square(
            dimension: config.size,
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: config.size / 5,
              color: fill,
              backgroundColor: front.withValues(alpha: 0.7),
            ),
          ),
        );
      case SmartBadgeType.count || SmartBadgeType.text:
        return Container(
          constraints: BoxConstraints(minWidth: size, minHeight: size),
          padding: EdgeInsets.symmetric(horizontal: size * 0.28),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(size),
          ),
          child: Text(
            config.displayText!,
            maxLines: 1,
            textScaler: scaler,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: config.size * 0.66,
              height: 1.2,
              fontWeight: FontWeight.w700,
              color: front,
            ).merge(config.textStyle),
          ),
        );
    }
  }
}
