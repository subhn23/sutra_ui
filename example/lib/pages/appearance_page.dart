import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'page_frame.dart';

double contrastRatio(Color a, Color b) {
  final l1 = a.computeLuminance(), l2 = b.computeLuminance();
  return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05);
}

class AppearancePage extends StatefulWidget {
  const AppearancePage({
    super.key,
    required this.accent,
    required this.onAccent,
  });

  final SuAccentChoice accent;
  final ValueChanged<SuAccentChoice> onAccent;

  @override
  State<AppearancePage> createState() => _AppearancePageState();
}

class _AppearancePageState extends State<AppearancePage> {
  bool _on = true;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    Widget row(String label, double ratio, double need) => Padding(
      padding: const EdgeInsets.symmetric(vertical: SuSpace.s1),
      child: Row(
        children: [
          Expanded(child: Text(label, style: SuType.subtle(c))),
          Text('${ratio.toStringAsFixed(1)} : 1', style: SuType.code(c)),
          const SizedBox(width: SuSpace.s3),
          SuTag(
            label: ratio >= need ? 'Pass' : 'Fail',
            status: ratio >= need ? SuStatus.success : SuStatus.error,
          ),
        ],
      ),
    );
    return PageFrame(
      title: 'Appearance',
      subtitle:
          'Pick an accent. Sutra keeps the hue you choose and adjusts only its '
          'lightness so text and graphics stay readable in light and dark.',
      children: [
        Section(
          title: 'Accent colour',
          note: 'Default is Cobalt. Choose Custom for any hex value.',
          child: SuAccentPicker(
            selected: widget.accent,
            onChanged: widget.onAccent,
          ),
        ),
        Section(
          title: 'Preview',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: SuSpace.s3,
                runSpacing: SuSpace.s3,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SuButton(label: 'Primary', onPressed: () {}),
                  SuButton(
                    label: 'Ghost',
                    kind: SuButtonKind.ghost,
                    onPressed: () {},
                  ),
                  const SuTag(label: 'Info', status: SuStatus.info),
                ],
              ),
              const SizedBox(height: SuSpace.s3),
              SuSwitchTile(
                label: 'Switch',
                value: _on,
                onChanged: (v) => setState(() => _on = v),
              ),
              const SizedBox(height: SuSpace.s3),
              const SuProgressBar(value: 0.6, label: 'Progress'),
              const SizedBox(height: SuSpace.s3),
              const SuNotification(
                title: 'Accent in context',
                message: 'Links, focus rings and selection use this colour.',
              ),
            ],
          ),
        ),
        Section(
          title: 'Contrast check',
          note: 'WCAG 2.2 AA: 4.5 : 1 for text, 3 : 1 for graphics.',
          child: Column(
            key: const Key('accent-contrast'),
            children: [
              row(
                'Text on accent fill',
                contrastRatio(c.onAccent, c.accent),
                4.5,
              ),
              row(
                'Accent text on layer',
                contrastRatio(c.accentText, c.layer),
                4.5,
              ),
              row(
                'Accent text on raised layer',
                contrastRatio(c.accentText, c.layerRaised),
                4.5,
              ),
              row(
                'Accent graphic on layer',
                contrastRatio(c.accent, c.layer),
                3,
              ),
              row(
                'Focus ring on background',
                contrastRatio(c.focus, c.background),
                3,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
