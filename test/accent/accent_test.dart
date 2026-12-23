import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

double _lum(Color c) => c.computeLuminance();

double _contrast(Color a, Color b) {
  final l1 = _lum(a);
  final l2 = _lum(b);
  final hi = max(l1, l2);
  final lo = min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

/// Seeds spread across the whole hue circle, at several saturations and
/// lightnesses, including near-white, near-black and gray.
Iterable<Color> _seeds() sync* {
  for (var h = 0; h < 360; h += 15) {
    for (final s in [0.15, 0.5, 0.9, 1.0]) {
      for (final l in [0.15, 0.35, 0.5, 0.7, 0.9]) {
        yield HSLColor.fromAHSL(1, h.toDouble(), s, l).toColor();
      }
    }
  }
  yield const Color(0xFF000000);
  yield const Color(0xFFFFFFFF);
  yield const Color(0xFF808080);
  yield const Color(0xFFFFFF00);
}

void main() {
  group('SuColors.forAccent keeps every accessibility guarantee', () {
    for (final b in Brightness.values) {
      test('for any seed in ${b.name} theme', () {
        for (final seed in _seeds()) {
          final c = SuColors.forAccent(seed, b);
          final why = 'seed ${seed.toARGB32().toRadixString(16)}';
          // Text on the accent fill.
          expect(
            _contrast(c.onAccent, c.accent),
            greaterThanOrEqualTo(4.5),
            reason: 'onAccent/accent, $why',
          );
          // Accent as a graphic (icons, focus, toggle track, slider).
          expect(
            _contrast(c.accent, c.layer),
            greaterThanOrEqualTo(3.0),
            reason: 'accent/layer, $why',
          );
          expect(
            _contrast(c.accent, c.background),
            greaterThanOrEqualTo(3.0),
            reason: 'accent/background, $why',
          );
          // Accent as text and icons on surfaces.
          expect(
            _contrast(c.accentText, c.layer),
            greaterThanOrEqualTo(4.5),
            reason: 'accentText/layer, $why',
          );
          expect(
            _contrast(c.accentText, c.layerRaised),
            greaterThanOrEqualTo(4.5),
            reason: 'accentText/layerRaised, $why',
          );
          expect(
            _contrast(c.focus, c.background),
            greaterThanOrEqualTo(3.0),
            reason: 'focus/background, $why',
          );
        }
      });
    }

    test('everything except the accent family is unchanged', () {
      final base = SuColors.light;
      final c = SuColors.forAccent(const Color(0xFFEF6C00), Brightness.light);
      expect(c.background, base.background);
      expect(c.layer, base.layer);
      expect(c.text, base.text);
      expect(c.positive, base.positive);
      expect(c.negative, base.negative);
      expect(c.accent, isNot(base.accent));
    });

    test('preserves the hue of a clearly coloured seed', () {
      for (var h = 0; h < 360; h += 30) {
        final seed = HSLColor.fromAHSL(1, h.toDouble(), 0.8, 0.5).toColor();
        for (final b in Brightness.values) {
          final out = HSLColor.fromColor(SuColors.forAccent(seed, b).accent);
          final diff = (out.hue - h).abs();
          expect(
            min(diff, 360 - diff),
            lessThan(4),
            reason: 'hue $h ${b.name}',
          );
        }
      }
    });

    test('the default cobalt preset reproduces the built-in themes', () {
      expect(
        SuColors.forAccent(SuAccents.cobalt.seed, Brightness.light).accent,
        SuColors.light.accent,
      );
      expect(
        SuColors.forAccent(SuAccents.cobalt.seed, Brightness.dark).accent,
        SuColors.dark.accent,
      );
    });
  });

  group('SuAccents presets', () {
    test('ids are unique and cobalt is the default', () {
      final ids = SuAccents.all.map((a) => a.id).toList();
      expect(ids.toSet().length, ids.length);
      expect(SuAccents.all.first, SuAccents.cobalt);
      expect(SuAccents.all.length, greaterThanOrEqualTo(7));
    });

    test('byId finds presets and returns null otherwise', () {
      expect(SuAccents.byId('teal'), SuAccents.teal);
      expect(SuAccents.byId('nope'), isNull);
    });

    test('every preset is usable in both themes', () {
      for (final p in SuAccents.all) {
        for (final b in Brightness.values) {
          final c = SuColors.forAccent(p.seed, b);
          expect(
            _contrast(c.onAccent, c.accent),
            greaterThanOrEqualTo(4.5),
            reason: p.id,
          );
        }
      }
    });
  });

  group('SuApp accent', () {
    testWidgets('applies the chosen accent to the theme', (t) async {
      late SuColors got;
      await t.pumpWidget(
        SuApp(
          brightness: Brightness.light,
          accent: SuAccents.orange.seed,
          home: Builder(
            builder: (c) {
              got = SuTheme.of(c);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(got, SuColors.forAccent(SuAccents.orange.seed, Brightness.light));
    });

    testWidgets('changing the accent rebuilds dependents', (t) async {
      final accent = ValueNotifier<Color>(SuAccents.teal.seed);
      addTearDown(accent.dispose);
      SuColors? got;
      await t.pumpWidget(
        ValueListenableBuilder<Color>(
          valueListenable: accent,
          builder: (_, seed, _) => SuApp(
            brightness: Brightness.dark,
            accent: seed,
            home: Builder(
              builder: (c) {
                got = SuTheme.of(c);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      final before = got!.accent;
      accent.value = SuAccents.purple.seed;
      await t.pump();
      expect(got!.accent, isNot(before));
    });
  });

  group('parsing hex colours', () {
    test('accepts 6-digit hex with or without #', () {
      expect(SuAccentColor.tryParseHex('#0F62FE'), const Color(0xFF0F62FE));
      expect(SuAccentColor.tryParseHex('0f62fe'), const Color(0xFF0F62FE));
      expect(SuAccentColor.tryParseHex(' #abc '), const Color(0xFFAABBCC));
    });

    test('rejects invalid input', () {
      for (final bad in ['', '#12', 'ggg', '#1234567', 'blue']) {
        expect(SuAccentColor.tryParseHex(bad), isNull, reason: bad);
      }
    });

    test('formats a colour as #RRGGBB', () {
      expect(SuAccentColor.toHex(const Color(0xFF0F62FE)), '#0F62FE');
    });
  });
}
