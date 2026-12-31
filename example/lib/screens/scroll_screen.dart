import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../app/design.dart';
import '../app/samples.dart';

class ScrollScreen extends StatefulWidget {
  const ScrollScreen({super.key});

  @override
  State<ScrollScreen> createState() => _ScrollScreenState();
}

class _ScrollScreenState extends State<ScrollScreen> {
  final _scroll = ScrollController();
  bool _hides = true;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      extendBody: true,
      appBar: AppBar(title: const Text('Scrolling')),
      body: Builder(
        builder: (context) => ListView.separated(
          controller: _scroll,
          padding: EdgeInsets.fromLTRB(
            Gaps.l,
            Gaps.m,
            Gaps.l,
            MediaQuery.paddingOf(context).bottom + Gaps.l,
          ),
          itemCount: 41,
          separatorBuilder: (_, _) => const SizedBox(height: Gaps.m),
          itemBuilder: (context, i) => i == 0
              ? SwitchListTile(
                  title: const Text('Hide while scrolling down'),
                  subtitle: const Text(
                    'The bar stays when a screen reader is on.',
                  ),
                  value: _hides,
                  onChanged: (value) => setState(() => _hides = value),
                )
              : Container(
                  height: 96,
                  padding: const EdgeInsets.all(20),
                  alignment: AlignmentDirectional.centerStart,
                  decoration: BoxDecoration(
                    color: i.isEven
                        ? scheme.primaryContainer
                        : scheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(cardRadius),
                  ),
                  child: Text('Story $i'),
                ),
        ),
      ),
      bottomNavigationBar: SmartBottomNavigationBar(
        items: sampleItems,
        scrollController: _scroll,
        scrollBehavior: SmartNavScrollBehavior(hideOnScroll: _hides),
      ),
    );
  }
}
