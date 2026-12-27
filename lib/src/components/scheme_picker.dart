import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../scheme.dart';
import '../tokens.dart';

/// A named, ready-made colour combination.
@immutable
class SuSchemePreset {
  const SuSchemePreset(this.id, this.name, this.scheme);

  final String id;
  final String name;
  final SuScheme scheme;
}

abstract final class SuSchemes {
  static const all = [
    SuSchemePreset(
      'neel',
      'Neel',
      SuScheme(primary: Color(0xFF2F4A8A), highlight: Color(0xFFC2872B)),
    ),
    SuSchemePreset(
      'geru',
      'Geru',
      SuScheme(primary: Color(0xFFA4472B), highlight: Color(0xFF6E8B5B)),
    ),
    SuSchemePreset(
      'mehendi',
      'Mehendi',
      SuScheme(primary: Color(0xFF52702C), highlight: Color(0xFFB4632F)),
    ),
    SuSchemePreset(
      'mor',
      'Mor',
      SuScheme(primary: Color(0xFF00727A), highlight: Color(0xFF3D4FA8)),
    ),
    SuSchemePreset(
      'jamun',
      'Jamun',
      SuScheme(primary: Color(0xFF6B2F75), highlight: Color(0xFFC2527A)),
    ),
    SuSchemePreset(
      'kesar',
      'Kesar',
      SuScheme(primary: Color(0xFFC25E00), highlight: Color(0xFF2E7D4F)),
    ),
    SuSchemePreset(
      'gulal',
      'Gulal',
      SuScheme(primary: Color(0xFFB0246B), highlight: Color(0xFF00838F)),
    ),
    SuSchemePreset(
      'haldi',
      'Haldi',
      SuScheme(primary: Color(0xFF8A6A00), highlight: Color(0xFF9C3524)),
    ),
    SuSchemePreset(
      'chai',
      'Chai',
      SuScheme(primary: Color(0xFF7A5238), highlight: Color(0xFFB98B5E)),
    ),
    SuSchemePreset(
      'kajal',
      'Kajal',
      SuScheme(
        primary: Color(0xFF3C4650),
        highlight: Color(0xFF7D8A96),
        neutral: Color(0xFF5F6B75),
      ),
    ),
  ];
}

/// Tiles that preview each scheme in the current design and brightness. The
/// first one, with a null scheme, keeps the design's own colours.
class SuSchemePicker extends StatelessWidget {
  const SuSchemePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.presets = SuSchemes.all,
    this.defaultLabel = 'Design',
  });

  final SuScheme? value;
  final ValueChanged<SuScheme?> onChanged;
  final List<SuSchemePreset> presets;
  final String defaultLabel;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final style = SuTheme.styleOf(context);
    final brightness = c.background.computeLuminance() > 0.2
        ? Brightness.light
        : Brightness.dark;
    final base = brightness == Brightness.dark ? style.dark : style.light;

    Widget tile(String id, String name, SuScheme? scheme) {
      final colors = scheme?.colors(brightness, base: base) ?? base;
      final selected = scheme == value;
      Widget quarter(Color colour) =>
          Expanded(child: ColoredBox(color: colour));
      Widget half(Color a, Color b) => Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [quarter(a), quarter(b)],
        ),
      );
      return Semantics(
        key: Key('su-scheme-$id'),
        button: true,
        selected: selected,
        label: '$name colour scheme',
        excludeSemantics: true,
        onTap: () => onChanged(scheme),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(scheme),
          child: SizedBox(
            width: 80,
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(3),
                  decoration: style.control(
                    c,
                    color: c.layer,
                    border: selected ? c.text : c.border,
                  ),
                  foregroundDecoration: selected ? style.outline(c.text) : null,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: style.clip(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              half(colors.accent, colors.secondary),
                              half(colors.layerRaised, colors.text),
                            ],
                          ),
                        ),
                      ),
                      if (selected)
                        Container(
                          color: colors.background,
                          padding: const EdgeInsets.all(2),
                          child: Icon(
                            LucideIcons.check,
                            size: 20,
                            color: colors.text,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: SuSpace.s1),
                Text(
                  name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: SuType.caption(c),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Wrap(
      spacing: SuSpace.s2,
      runSpacing: SuSpace.s3,
      children: [
        tile('default', defaultLabel, null),
        for (final p in presets) tile(p.id, p.name, p.scheme),
      ],
    );
  }
}
