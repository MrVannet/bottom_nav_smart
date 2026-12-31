import 'package:material_ui/material_ui.dart';
import 'package:smart_bottom_nav/smart_bottom_nav.dart';

import '../app/samples.dart';
import '../widgets/common.dart';

class AnimationScreen extends StatefulWidget {
  const AnimationScreen({super.key});

  @override
  State<AnimationScreen> createState() => _AnimationScreenState();
}

class _AnimationScreenState extends State<AnimationScreen> {
  SmartNavAnimation _animation = SmartNavAnimation.liquid;
  SmartNavMotion _motion = const SmartNavMotion();

  void _set(SmartNavMotion motion) => setState(() => _motion = motion);

  @override
  Widget build(BuildContext context) => DemoPage(
    isTab: true,
    title: 'Motion',
    subtitle: 'Choose an animation, then tap the items. Try tapping fast.',
    children: [
      PreviewStage(
        height: 180,
        bar: SmartBottomNavigationBar(
          items: sampleItems,
          style: SmartNavStyle.floating,
          animation: _animation,
          motion: _motion,
        ),
      ),
      Section(
        title: 'Animation',
        child: ChoiceChips(
          values: SmartNavAnimation.values,
          selected: _animation,
          nameOf: (value) => value.name,
          onSelected: (value) => setState(() => _animation = value),
        ),
      ),
      Section(
        title: 'Timing',
        child: Column(
          children: [
            ValueSlider(
              label: 'Duration',
              value: _motion.duration.inMilliseconds.toDouble(),
              min: 100,
              max: 1500,
              onChanged: (v) => _set(
                _motion.copyWith(duration: Duration(milliseconds: v.round())),
              ),
            ),
            ValueSlider(
              label: 'Intensity',
              value: _motion.intensity,
              max: 2,
              onChanged: (v) => _set(_motion.copyWith(intensity: v)),
            ),
            ValueSlider(
              label: 'Stiffness',
              value: _motion.stiffness,
              min: 50,
              max: 800,
              onChanged: (v) => _set(_motion.copyWith(stiffness: v)),
            ),
            ValueSlider(
              label: 'Damping',
              value: _motion.damping,
              min: 6,
              max: 60,
              onChanged: (v) => _set(_motion.copyWith(damping: v)),
            ),
          ],
        ),
      ),
      Section(
        title: 'A new tap during an animation',
        child: ChoiceChips(
          values: SmartNavInterruption.values,
          selected: _motion.interruption,
          nameOf: (value) => value.name,
          onSelected: (v) => _set(_motion.copyWith(interruption: v)),
        ),
      ),
      CodeBlock('''
SmartBottomNavigationBar(
  animation: SmartNavAnimation.${_animation.name},
  motion: const SmartNavMotion(
    duration: Duration(milliseconds: ${_motion.duration.inMilliseconds}),
    intensity: ${_motion.intensity.toStringAsFixed(2)},
    stiffness: ${_motion.stiffness.round()},
    damping: ${_motion.damping.round()},
    interruption: SmartNavInterruption.${_motion.interruption.name},
  ),
  items: items,
)'''),
    ],
  );
}
