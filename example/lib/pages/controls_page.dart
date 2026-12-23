import 'package:flutter/widgets.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'page_frame.dart';

class ControlsPage extends StatefulWidget {
  const ControlsPage({super.key});

  @override
  State<ControlsPage> createState() => _ControlsPageState();
}

class _ControlsPageState extends State<ControlsPage> {
  int _presses = 0;
  bool _switch = false;
  double _slider = 40;
  String _period = 'Daily';
  int _meter = 2;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return PageFrame(
      title: 'Controls',
      subtitle: 'Interactive components. Try mouse, touch and keyboard (Tab, Enter, arrows).',
      children: [
        Section(
          title: 'Buttons',
          note: 'One primary button per view. Ghost for the lowest emphasis.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: SuSpace.s3,
                runSpacing: SuSpace.s3,
                children: [
                  SuButton(
                    key: const Key('demo-button'),
                    label: 'Press me',
                    icon: LucideIcons.arrowRight,
                    onPressed: () => setState(() => _presses++),
                  ),
                  SuButton(
                    label: 'Secondary',
                    kind: SuButtonKind.secondary,
                    onPressed: () {},
                  ),
                  SuButton(
                    label: 'Tertiary',
                    kind: SuButtonKind.tertiary,
                    onPressed: () {},
                  ),
                  SuButton(
                    label: 'Ghost',
                    kind: SuButtonKind.ghost,
                    onPressed: () {},
                  ),
                  const SuButton(label: 'Disabled', onPressed: null),
                ],
              ),
              const SizedBox(height: SuSpace.s3),
              Text(
                'Pressed $_presses ${_presses == 1 ? 'time' : 'times'}',
                style: SuType.subtle(c),
              ),
            ],
          ),
        ),
        Section(
          title: 'Switch',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SuSwitchTile(
                key: const Key('demo-switch'),
                label: 'Enable notifications',
                value: _switch,
                onChanged: (v) => setState(() => _switch = v),
              ),
              Text(
                _switch ? 'Switch is on' : 'Switch is off',
                style: SuType.subtle(c),
              ),
            ],
          ),
        ),
        Section(
          title: 'Slider',
          note: 'Drag, tap, or focus and use the arrow keys.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('Value', style: SuType.body(c))),
                  Text('${_slider.round()}', style: SuType.heading(c)),
                ],
              ),
              SuSlider(
                key: const Key('demo-slider'),
                label: 'Demo value',
                min: 0,
                max: 100,
                divisions: 100,
                value: _slider,
                onChanged: (v) => setState(() => _slider = v),
              ),
            ],
          ),
        ),
        Section(
          title: 'Segmented control',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SuSegmented<String>(
                options: const {
                  'Daily': 'Daily',
                  'Weekly': 'Weekly',
                  'Monthly': 'Monthly',
                },
                value: _period,
                onChanged: (v) => setState(() => _period = v),
              ),
              const SizedBox(height: SuSpace.s3),
              Text('Selected: $_period', style: SuType.subtle(c)),
            ],
          ),
        ),
        Section(
          title: 'Meter',
          note: 'Segmented meter, for strength or progress. Tap a level.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SuMeter(
                segments: 4,
                filled: _meter,
                color: switch (_meter) {
                  <= 1 => c.negative,
                  2 => c.notice,
                  _ => c.positive,
                },
              ),
              const SizedBox(height: SuSpace.s3),
              SuSegmented<int>(
                options: const {
                  1: 'Weak',
                  2: 'Fair',
                  3: 'Strong',
                  4: 'Excellent',
                },
                value: _meter,
                onChanged: (v) => setState(() => _meter = v),
              ),
            ],
          ),
        ),
        Section(
          title: 'Secret text',
          note: 'Monospaced and selectable, for passwords and codes.',
          child: const SuSelectableText('9fQ#x2Lm!vT7pZ4c'),
        ),
      ],
    );
  }
}
