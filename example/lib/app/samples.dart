import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

const sampleItems = [
  SmartNavItem(
    id: 'home',
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
    label: 'Home',
  ),
  SmartNavItem(id: 'explore', icon: Icons.search_rounded, label: 'Explore'),
  SmartNavItem(
    id: 'cart',
    icon: Icons.shopping_cart_outlined,
    activeIcon: Icons.shopping_cart_rounded,
    label: 'Cart',
    badgeCount: 3,
  ),
  SmartNavItem(
    id: 'inbox',
    icon: Icons.mail_outline_rounded,
    activeIcon: Icons.mail_rounded,
    label: 'Inbox',
    badge: SmartBadgeConfig.dot(semanticLabel: 'New messages'),
  ),
  SmartNavItem(
    id: 'profile',
    icon: Icons.person_outline_rounded,
    activeIcon: Icons.person_rounded,
    label: 'Profile',
  ),
];

/// The name and a short description of a style.
(String, String) describe(SmartNavStyle style) => switch (style) {
  SmartNavStyle.liquidGlass => (
    'Liquid Glass',
    'Blur, light and a drop that flows',
  ),
  SmartNavStyle.floating => ('Floating', 'A solid capsule above the page'),
  SmartNavStyle.pill => ('Smart Pill', 'The selected item opens its label'),
  SmartNavStyle.dynamicIsland => (
    'Dynamic Island',
    'Opens into items and actions',
  ),
  SmartNavStyle.curved => ('Curved', 'A dip that follows the selection'),
  SmartNavStyle.notched => ('Notched', 'A notch for the main action'),
  SmartNavStyle.minimal => ('Minimal', 'Only type, icons and a dot'),
  SmartNavStyle.material3 => ('Material 3', 'Tonal indicator and ripples'),
  SmartNavStyle.gradient => ('Gradient', 'A gradient that turns slowly'),
  SmartNavStyle.ecommerce => ('E-commerce', 'A raised cart with its count'),
  SmartNavStyle.neon => ('Neon', 'Light runs around a dark bar'),
  SmartNavStyle.morphing => ('Morphing', 'Shapes change from item to item'),
  SmartNavStyle.custom => ('Custom', 'Your own builders and painters'),
};

/// The bar of the demo for [style], with the options that show it best.
class StyleBar extends StatefulWidget {
  const StyleBar({super.key, required this.style, this.controller});

  final SmartNavStyle style;
  final SmartNavController? controller;

  @override
  State<StyleBar> createState() => _StyleBarState();
}

class _StyleBarState extends State<StyleBar> {
  bool _open = false;

  static final _customBuilders = SmartNavBuilders(
    background: _paper,
    indicator: _ticket,
  );

  static Widget _paper(BuildContext context, SmartNavDetails details) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: details.palette.background,
          border: Border(
            top: BorderSide(color: details.palette.active, width: 3),
          ),
        ),
      );

  static Widget _ticket(BuildContext context, SmartNavDetails details) =>
      SmartIndicator(
        details: details,
        paint: (canvas, frame) {
          final rect = frame.rect;
          final path = Path()
            ..moveTo(rect.center.dx - 9, 0)
            ..lineTo(rect.center.dx + 9, 0)
            ..lineTo(rect.center.dx, 9)
            ..close()
            ..addRRect(
              RRect.fromRectAndRadius(
                rect.deflate(8),
                const Radius.circular(6),
              ),
            );
          canvas.drawPath(path, Paint()..color = details.palette.indicator);
        },
      );

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 1)),
    );

  List<SmartNavAction> _actionsFor(String? id) => switch (id) {
    'cart' => [
      SmartNavAction(
        label: 'Checkout',
        icon: Icons.credit_card_rounded,
        onPressed: () => _say('Checkout'),
      ),
    ],
    'inbox' => [
      SmartNavAction(
        label: 'Write',
        icon: Icons.edit_rounded,
        onPressed: () => _say('Write'),
      ),
      SmartNavAction(
        label: 'Archive',
        icon: Icons.archive_outlined,
        onPressed: () => _say('Archive'),
      ),
    ],
    _ => const [],
  };

  @override
  Widget build(BuildContext context) => SmartBottomNavigationBar(
    items: sampleItems,
    controller: widget.controller,
    style: widget.style,
    enableHapticFeedback: true,
    builders: widget.style == SmartNavStyle.custom
        ? _customBuilders
        : const SmartNavBuilders(),
    config: SmartNavConfig(
      gradient: const SmartGradientConfig(animate: true),
      island: SmartIslandConfig(actionsFor: _actionsFor),
    ),
    centerAction: widget.style == SmartNavStyle.notched
        ? SmartNavAction(
            label: _open ? 'Close' : 'Create',
            icon: Icons.add_rounded,
            active: _open,
            onPressed: () => setState(() => _open = !_open),
          )
        : null,
  );
}
