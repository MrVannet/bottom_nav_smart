import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../app/design.dart';
import '../app/samples.dart';
import '../widgets/common.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DemoPage(
      isTab: true,
      title: 'Styles',
      subtitle: 'Every bar here works. Tap its items, or open it on a page.',
      children: [
        for (final style in SmartNavStyle.values)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(describe(style).$1, style: text.titleLarge),
                        Text(describe(style).$2, style: text.bodyMedium),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Open ${describe(style).$1}',
                    icon: const Icon(Icons.open_in_full_rounded),
                    onPressed: () => context.push('/styles/${style.name}'),
                  ),
                ],
              ),
              const SizedBox(height: Gaps.s),
              PreviewStage(height: 190, bar: StyleBar(style: style)),
            ],
          ),
      ],
    );
  }
}
