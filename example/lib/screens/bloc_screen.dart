import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../app/design.dart';
import '../app/samples.dart';
import '../state/shop_state.dart';
import '../widgets/common.dart';

/// A Cubit owns the tab, and a Bloc owns the cart.
class BlocScreen extends StatelessWidget {
  const BlocScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => TabCubit()),
      BlocProvider(create: (_) => CartBloc()),
    ],
    child: Builder(
      builder: (context) {
        final tab = context.watch<TabCubit>().state;
        final count = context.watch<CartBloc>().state;
        return DemoPage(
          title: 'BLoC and Cubit',
          bar: SmartBottomNavigationBar(
            style: SmartNavStyle.ecommerce,
            currentId: tab,
            onItemSelected: (item) => context.read<TabCubit>().select(item.id),
            items: [
              for (final item in sampleItems)
                item.id == 'cart' ? item.withBadgeCount(count) : item,
            ],
          ),
          children: [
            Section(
              title: 'Tab: $tab',
              child: Text(
                count == 1
                    ? '1 product in the cart'
                    : '$count products in the cart',
              ),
            ),
            Wrap(
              spacing: Gaps.s,
              children: [
                FilledButton.icon(
                  onPressed: () =>
                      context.read<CartBloc>().add(const ProductAdded()),
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: const Text('Add product'),
                ),
                TextButton(
                  onPressed: () =>
                      context.read<CartBloc>().add(const CartCleared()),
                  child: const Text('Clear cart'),
                ),
              ],
            ),
            const CodeBlock('''
final tab = context.watch<TabCubit>().state;
final count = context.watch<CartBloc>().state;

SmartBottomNavigationBar(
  currentId: tab,
  onItemSelected: (item) => context.read<TabCubit>().select(item.id),
  items: [
    for (final item in items)
      item.id == 'cart' ? item.withBadgeCount(count) : item,
  ],
)'''),
          ],
        );
      },
    ),
  );
}
