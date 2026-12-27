import 'package:flutter/widgets.dart';
import 'package:material_color_utilities/material_color_utilities.dart';

import 'tokens.dart';

/// A user-chosen colour combination. Like a Material 3 theme builder, it takes
/// seed colours and derives tonal palettes (HCT), so every pairing keeps its
/// contrast in light and dark. Shape and type still come from the `SuStyle`.
@immutable
class SuScheme {
  const SuScheme({required this.primary, this.highlight, this.neutral});

  /// Actions and accents.
  final Color primary;

  /// Feature surfaces such as figure cards. Derived from [primary] if null.
  final Color? highlight;

  /// Tint of backgrounds and text. Derived from [primary] if null.
  final Color? neutral;

  static TonalPalette _palette(Color seed, double? chroma) {
    final hct = Hct.fromInt(seed.toARGB32());
    return TonalPalette.of(hct.hue, chroma ?? hct.chroma);
  }

  TonalPalette get primaryTones => _palette(primary, null);

  TonalPalette get highlightTones =>
      highlight == null ? _palette(primary, 24) : _palette(highlight!, null);

  TonalPalette get neutralTones => _palette(neutral ?? primary, 6);

  /// The full palette. Status colours keep the hue of [base].
  SuColors colors(Brightness brightness, {required SuColors base}) {
    final dark = brightness == Brightness.dark;
    final p = primaryTones, h = highlightTones, n = neutralTones;
    Color tone(TonalPalette t, int light, int night) =>
        Color(t.get(dark ? night : light));
    Color status(Color c) => tone(_palette(c, null), 35, 80);
    return SuColors(
      background: tone(n, 96, 8),
      layer: tone(n, 99, 12),
      layerRaised: tone(n, 92, 20),
      border: tone(n, 80, 30),
      borderStrong: tone(n, 50, 60),
      text: tone(n, 10, 92),
      textSubtle: tone(n, 30, 80),
      accent: tone(p, 40, 80),
      onAccent: tone(p, 100, 20),
      accentText: tone(p, 35, 80),
      focus: tone(p, 40, 90),
      secondary: tone(h, 88, 30),
      onSecondary: tone(h, 10, 92),
      positive: status(base.positive),
      notice: status(base.notice),
      negative: status(base.negative),
      font: base.font,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SuScheme &&
      other.primary == primary &&
      other.highlight == highlight &&
      other.neutral == neutral;

  @override
  int get hashCode => Object.hash(primary, highlight, neutral);
}
