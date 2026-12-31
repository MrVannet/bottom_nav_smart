import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../app/samples.dart';
import '../widgets/common.dart';

class GlassScreen extends StatefulWidget {
  const GlassScreen({super.key});

  @override
  State<GlassScreen> createState() => _GlassScreenState();
}

class _GlassScreenState extends State<GlassScreen> {
  SmartGlassConfig _glass = const SmartGlassConfig();

  void _set(SmartGlassConfig glass) => setState(() => _glass = glass);

  @override
  Widget build(BuildContext context) => DemoPage(
    isTab: true,
    title: 'Glass',
    subtitle: 'Drawn by Flutter. Similar to Apple’s material, not the same.',
    children: [
      PreviewStage(
        bar: SmartBottomNavigationBar(items: sampleItems, glassConfig: _glass),
      ),
      Section(
        title: 'Look',
        child: Column(
          children: [
            ValueSlider(
              label: 'Blur',
              value: _glass.blur,
              max: 50,
              onChanged: (v) => _set(_glass.copyWith(blur: v)),
            ),
            ValueSlider(
              label: 'Opacity',
              value: _glass.opacity,
              max: 1,
              onChanged: (v) => _set(_glass.copyWith(opacity: v)),
            ),
            ValueSlider(
              label: 'Refraction',
              value: _glass.refraction,
              max: 1,
              onChanged: (v) => _set(_glass.copyWith(refraction: v)),
            ),
            ValueSlider(
              label: 'Reflection',
              value: _glass.reflection,
              max: 1,
              onChanged: (v) => _set(_glass.copyWith(reflection: v)),
            ),
            ValueSlider(
              label: 'Highlight',
              value: _glass.highlightIntensity,
              max: 1,
              onChanged: (v) => _set(_glass.copyWith(highlightIntensity: v)),
            ),
            ValueSlider(
              label: 'Radius',
              value: _glass.borderRadius,
              max: 40,
              onChanged: (v) => _set(_glass.copyWith(borderRadius: v)),
            ),
          ],
        ),
      ),
      Section(
        title: 'Quality',
        child: ChoiceChips(
          values: SmartGlassQuality.values,
          selected: _glass.quality,
          nameOf: (value) => value.name,
          onSelected: (v) => _set(_glass.copyWith(quality: v)),
        ),
      ),
      Card(
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Light follows the selection'),
              value: _glass.dynamicLighting,
              onChanged: (v) => _set(_glass.copyWith(dynamicLighting: v)),
            ),
            SwitchListTile(
              title: const Text('More tint for readable labels'),
              value: _glass.adaptiveContrast,
              onChanged: (v) => _set(_glass.copyWith(adaptiveContrast: v)),
            ),
          ],
        ),
      ),
      CodeBlock('''
SmartBottomNavigationBar(
  style: SmartNavStyle.liquidGlass,
  glassConfig: const SmartGlassConfig(
    blur: ${_glass.blur.round()},
    opacity: ${_glass.opacity.toStringAsFixed(2)},
    borderRadius: ${_glass.borderRadius.round()},
    refraction: ${_glass.refraction.toStringAsFixed(2)},
    reflection: ${_glass.reflection.toStringAsFixed(2)},
    highlightIntensity: ${_glass.highlightIntensity.toStringAsFixed(2)},
    dynamicLighting: ${_glass.dynamicLighting},
    adaptiveContrast: ${_glass.adaptiveContrast},
    quality: SmartGlassQuality.${_glass.quality.name},
  ),
  items: items,
)'''),
    ],
  );
}
