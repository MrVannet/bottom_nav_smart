import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/design.dart';

/// A scrolling page with a title and content of a readable width.
class DemoPage extends StatelessWidget {
  const DemoPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.bar,
    this.isTab = false,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? bar;

  /// Tabs have no app bar.
  final bool isTab;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final page = Builder(
      builder: (context) {
        final padding = MediaQuery.paddingOf(context);
        return LayoutBuilder(
          builder: (context, constraints) {
            final free = math.max(
              0.0,
              (constraints.maxWidth - maxPageWidth) / 2,
            );
            return ListView(
              padding: EdgeInsets.fromLTRB(
                free + Gaps.l,
                (isTab ? padding.top : 0) + Gaps.l,
                free + Gaps.l,
                padding.bottom + Gaps.xl,
              ),
              children: [
                if (isTab) Text(title, style: text.displaySmall),
                if (subtitle != null)
                  Padding(
                    padding: EdgeInsets.only(top: isTab ? Gaps.s : 0),
                    child: Text(
                      subtitle!,
                      style: text.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                const SizedBox(height: Gaps.l),
                for (final child in children) ...[
                  child,
                  const SizedBox(height: Gaps.l),
                ],
              ],
            );
          },
        );
      },
    );
    return Scaffold(
      extendBody: true,
      appBar: isTab ? null : AppBar(title: Text(title)),
      body: page,
      bottomNavigationBar: bar,
    );
  }
}

/// A card with a small heading.
class Section extends StatelessWidget {
  const Section({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: Gaps.m),
          child,
        ],
      ),
    ),
  );
}

/// A bright area with [bar] at its bottom.
class PreviewStage extends StatelessWidget {
  const PreviewStage({super.key, required this.bar, this.height = 230});

  final Widget bar;
  final double height;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(cardRadius),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            const Positioned.fill(child: ArtBackground()),
            Align(
              alignment: Alignment.bottomCenter,
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                removeBottom: true,
                removeLeft: true,
                removeRight: true,
                child: bar,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A gradient with circles, so that glass has something to blur.
class ArtBackground extends StatelessWidget {
  const ArtBackground({super.key});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _ArtPainter(Theme.of(context).colorScheme),
    ),
  );
}

class _ArtPainter extends CustomPainter {
  const _ArtPainter(this.scheme);

  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()..shader = heroGradient(scheme).createShader(rect),
      );
    for (final (x, y, r, alpha) in const [
      (0.12, 0.25, 0.18, 0.28),
      (0.85, 0.18, 0.26, 0.20),
      (0.62, 0.86, 0.14, 0.42),
      (0.28, 0.92, 0.20, 0.30),
    ]) {
      canvas.drawCircle(
        Offset(size.width * x, size.height * y),
        size.longestSide * r,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_ArtPainter oldDelegate) => scheme != oldDelegate.scheme;
}

/// Code with a copy button.
class CodeBlock extends StatelessWidget {
  const CodeBlock(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.surfaceContainerHighest,
      child: Stack(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 20, 60, 20),
            child: SelectableText(
              code,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
          ),
          PositionedDirectional(
            top: Gaps.s,
            end: Gaps.s,
            child: IconButton.filledTonal(
              tooltip: 'Copy code',
              icon: const Icon(Icons.copy_rounded, size: 18),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await Clipboard.setData(ClipboardData(text: code));
                messenger
                  ..hideCurrentSnackBar()
                  ..showSnackBar(const SnackBar(content: Text('Code copied')));
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A labelled slider.
class ValueSlider extends StatelessWidget {
  const ValueSlider({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    this.min = 0,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  String get _text => max <= 2 ? value.toStringAsFixed(2) : '${value.round()}';

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 92, child: Text(label)),
      Expanded(
        child: Slider(
          value: value,
          min: min,
          max: max,
          label: _text,
          semanticFormatterCallback: (_) => '$label $_text',
          onChanged: onChanged,
        ),
      ),
      SizedBox(width: 44, child: Text(_text, textAlign: TextAlign.end)),
    ],
  );
}

/// Chips to choose one value.
class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({
    super.key,
    required this.values,
    required this.selected,
    required this.nameOf,
    required this.onSelected,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) nameOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Gaps.s,
    runSpacing: Gaps.xs,
    children: [
      for (final value in values)
        ChoiceChip(
          label: Text(nameOf(value)),
          selected: value == selected,
          showCheckmark: false,
          onSelected: (_) => onSelected(value),
        ),
    ],
  );
}
