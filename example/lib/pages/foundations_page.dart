import 'package:flutter/widgets.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'page_frame.dart';

String hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

class FoundationsPage extends StatelessWidget {
  const FoundationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final swatches = <String, Color>{
      'background': c.background,
      'layer': c.layer,
      'layerRaised': c.layerRaised,
      'border': c.border,
      'borderStrong': c.borderStrong,
      'text': c.text,
      'textSubtle': c.textSubtle,
      'accent': c.accent,
      'onAccent': c.onAccent,
      'accentText': c.accentText,
      'focus': c.focus,
      'secondary': c.secondary,
      'onSecondary': c.onSecondary,
      'positive': c.positive,
      'notice': c.notice,
      'negative': c.negative,
    };
    return PageFrame(
      title: 'Foundations',
      subtitle: 'Colour, type, spacing and shape tokens.',
      children: [
        Section(
          title: 'Colour',
          note: 'Colour carries meaning. Green, amber and red are status only.',
          child: Wrap(
            spacing: SuSpace.s3,
            runSpacing: SuSpace.s3,
            children: [
              for (final e in swatches.entries)
                _Swatch(name: e.key, color: e.value),
            ],
          ),
        ),
        Section(
          title: 'Typography',
          note: 'IBM Plex Sans for text, IBM Plex Mono for secrets and code.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Display 42', style: SuType.display(c)),
              Text('Title 28', style: SuType.title(c)),
              Text('Heading 18', style: SuType.heading(c)),
              Text(
                'Body 16. The quick brown fox jumps over the lazy dog.',
                style: SuType.body(c),
              ),
              Text(
                'Subtle 14 for secondary information.',
                style: SuType.subtle(c),
              ),
              Text('Caption 12 for fine print', style: SuType.caption(c)),
              const SizedBox(height: SuSpace.s2),
              Text('Code 14: otpauth://totp/Acme:alice', style: SuType.code(c)),
              const SizedBox(height: SuSpace.s2),
              Text('k7#Xp2!mQ9vL', style: SuType.secret(c)),
            ],
          ),
        ),
        Section(
          title: 'Spacing',
          note: 'A 4-pt scale. Use SuSpace, not raw numbers.',
          child: Column(
            children: [
              for (final e in {
                's1': SuSpace.s1,
                's2': SuSpace.s2,
                's3': SuSpace.s3,
                's4': SuSpace.s4,
                's5': SuSpace.s5,
                's6': SuSpace.s6,
                's7': SuSpace.s7,
                's8': SuSpace.s8,
              }.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(
                          '${e.key} · ${e.value.toInt()}',
                          style: SuType.code(c),
                        ),
                      ),
                      Container(
                        width: e.value,
                        height: 12,
                        decoration: BoxDecoration(color: c.accent),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Section(
          title: 'Shape and layers',
          note:
              'Corners are always square. Depth is a tonal step plus a 1 px '
              'border. There are no shadows and no rounded shapes.',
          child: Container(
            padding: const EdgeInsets.all(SuSpace.s4),
            color: c.background,
            child: Container(
              padding: const EdgeInsets.all(SuSpace.s4),
              decoration: BoxDecoration(
                color: c.layer,
                border: Border.all(color: c.border),
              ),
              child: Container(
                padding: const EdgeInsets.all(SuSpace.s4),
                color: c.layerRaised,
                child: Text(
                  'background → layer → layerRaised',
                  style: SuType.code(c),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color});
  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return SizedBox(
      key: Key('swatch-$name'),
      width: 136,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: c.border),
            ),
          ),
          const SizedBox(height: SuSpace.s1),
          Text(name, style: SuType.subtle(c).copyWith(color: c.text)),
          Text(hex(color), style: SuType.code(c).copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}
