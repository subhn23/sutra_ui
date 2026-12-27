import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// A named accent preset. Mirrors the palette list used in the GPIL app.
class SuAccentPalette {
  const SuAccentPalette({
    required this.id,
    required this.name,
    required this.seed,
  });

  final String id;
  final String name;
  final Color seed;
}

abstract final class SuAccents {
  static const cobalt = SuAccentPalette(
    id: 'cobalt',
    name: 'Cobalt',
    seed: Color(0xFF0F62FE),
  );
  static const indigo = SuAccentPalette(
    id: 'indigo',
    name: 'Indigo',
    seed: Color(0xFF3F51B5),
  );
  static const teal = SuAccentPalette(
    id: 'teal',
    name: 'Teal',
    seed: Color(0xFF00897B),
  );
  static const green = SuAccentPalette(
    id: 'green',
    name: 'Green',
    seed: Color(0xFF2E7D32),
  );
  static const orange = SuAccentPalette(
    id: 'orange',
    name: 'Orange',
    seed: Color(0xFFEF6C00),
  );
  static const purple = SuAccentPalette(
    id: 'purple',
    name: 'Purple',
    seed: Color(0xFF6A1B9A),
  );
  static const slate = SuAccentPalette(
    id: 'slate',
    name: 'Slate',
    seed: Color(0xFF455A64),
  );
  static const crimson = SuAccentPalette(
    id: 'crimson',
    name: 'Crimson',
    seed: Color(0xFFC62828),
  );

  /// The default (cobalt) comes first.
  static const all = [
    cobalt,
    indigo,
    teal,
    green,
    orange,
    purple,
    slate,
    crimson,
  ];

  static SuAccentPalette? byId(String id) {
    for (final p in all) {
      if (p.id == id) return p;
    }
    return null;
  }
}

abstract final class SuAccentColor {
  /// Parses `#RGB`, `#RRGGBB` (the `#` is optional). Returns null if invalid.
  static Color? tryParseHex(String input) {
    var s = input.trim();
    if (s.startsWith('#')) s = s.substring(1);
    if (s.length == 3) s = s.split('').map((c) => '$c$c').join();
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(s)) return null;
    return Color(0xFF000000 | int.parse(s, radix: 16));
  }

  static String toHex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

// ── Contrast-safe derivation ────────────────────────────────────────────────

/// Largest-lightness colour with the seed's hue and saturation whose relative
/// luminance does not exceed [target].
Color _atMostLuminance(Color seed, double target) {
  if (seed.computeLuminance() <= target) return seed;
  final hsl = HSLColor.fromColor(seed);
  var lo = 0.0, hi = hsl.lightness;
  for (var i = 0; i < 40; i++) {
    final mid = (lo + hi) / 2;
    if (hsl.withLightness(mid).toColor().computeLuminance() <= target) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return hsl.withLightness(lo).toColor();
}

/// Smallest-lightness colour with the seed's hue and saturation whose relative
/// luminance is at least [target].
Color _atLeastLuminance(Color seed, double target) {
  if (seed.computeLuminance() >= target) return seed;
  final hsl = HSLColor.fromColor(seed);
  var lo = hsl.lightness, hi = 1.0;
  for (var i = 0; i < 40; i++) {
    final mid = (lo + hi) / 2;
    if (hsl.withLightness(mid).toColor().computeLuminance() >= target) {
      hi = mid;
    } else {
      lo = mid;
    }
  }
  return hsl.withLightness(hi).toColor();
}

/// The accent family (fill, text, focus) for [seed], tuned per brightness so
/// that every pairing keeps WCAG contrast. Only the lightness of the seed is
/// ever changed; its hue is kept.
SuColors resolveAccent(Color seed, Brightness brightness, {SuColors? base}) {
  base ??= brightness == Brightness.dark ? SuColors.dark : SuColors.light;
  final Color fill;
  final Color text;
  final Color focus;
  if (brightness == Brightness.dark) {
    // White text on the fill needs luminance <= ~0.18; as a graphic on the
    // the layer it needs 3:1 (~0.16 on #262626, higher on a lighter layer).
    final floor = math.max(
      0.1585,
      3 * (base.layer.computeLuminance() + 0.05) - 0.05,
    );
    final target = math.max(0.17, floor + 0.003);
    final l = seed.computeLuminance();
    fill = (l >= floor && l <= 0.18)
        ? seed
        : (l < floor + 0.0035
              ? _atLeastLuminance(seed, target)
              : _atMostLuminance(seed, target));
    text = _atLeastLuminance(fill, 0.40);
    focus = const Color(0xFFFFFFFF);
  } else {
    fill = _atMostLuminance(seed, 0.17);
    // Mid-tone backgrounds need darker accent text than near-white ones.
    final onPage = (base.background.computeLuminance() + 0.05) / 4.55 - 0.05;
    text = _atMostLuminance(fill, math.min(0.13, onPage));
    focus = fill;
  }
  return base.copyWithAccent(
    accent: fill,
    onAccent: const Color(0xFFFFFFFF),
    accentText: text,
    focus: focus,
  );
}
