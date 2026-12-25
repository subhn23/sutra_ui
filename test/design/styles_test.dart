import 'dart:async';

import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

import '../components/catalogue.dart';
import '../components/harness.dart';
import '../load_fonts.dart';

/// Every design must keep the contrast and layout guarantees. `sharp` is
/// covered by the other tests; flatness is its rule alone.
double _ratio(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

void _expectReadable(SuStyle style, SuColors c) {
  void pair(String name, Color a, Color b, double min) =>
      expect(_ratio(a, b), greaterThanOrEqualTo(min), reason: name);
  for (final surface in [c.background, c.layer]) {
    pair('text', c.text, surface, 4.5);
    pair('subtle text', c.textSubtle, surface, 4.5);
    pair('accent text', c.accentText, surface, 4.5);
    pair('positive', c.positive, surface, 4.5);
    pair('notice', c.notice, surface, 4.5);
    pair('negative', c.negative, surface, 4.5);
    pair('focus', c.focus, surface, 3);
  }
  pair('accent graphic', c.accent, c.layer, 3);
  pair('control border', c.borderStrong, c.layer, 3);
  pair('on accent', c.onAccent, c.accent, 4.5);
  pair('on secondary', c.onSecondary, c.secondary, 4.5);
  pair('on primary', style.onPrimary(c), style.primary(c), 4.5);
}

void main() {
  setUpAll(loadSutraFonts);

  for (final style in SuStyle.all.where((s) => s != SuStyle.sharp)) {
    group(style.name, () {
      for (final b in Brightness.values) {
        final palette = b == Brightness.dark ? style.dark : style.light;

        test('palette and every accent are readable, ${b.name}', () {
          _expectReadable(style, palette);
          for (final accent in SuAccents.all) {
            _expectReadable(
              style,
              SuColors.forAccent(accent.seed, b, base: palette),
            );
          }
        });

        for (final name in catalogue().keys) {
          testWidgets('$name fits a narrow phone at 200% text, ${b.name}', (
            t,
          ) async {
            await pumpSu(
              t,
              SingleChildScrollView(
                child: SizedBox(width: 320, child: catalogue()[name]),
              ),
              size: const Size(320, 700),
              brightness: b,
              textScale: 2,
              style: style,
            );
            await t.pump(const Duration(milliseconds: 200));
            expect(t.takeException(), isNull);
          });
        }
      }

      // Reads rendered pixels, which catches what palette pairs cannot, such as
      // a shadow showing through a fill. macOS only, as in the sweep test.
      for (final b in Brightness.values) {
        testWidgets('button text is readable as drawn, ${b.name}', (t) async {
          final handle = t.ensureSemantics();
          await pumpSu(
            t,
            Builder(
              builder: (context) => ColoredBox(
                color: SuTheme.of(context).background,
                child: Wrap(
                  spacing: SuSpace.s5,
                  runSpacing: SuSpace.s5,
                  children: [
                    for (final kind in SuButtonKind.values)
                      SuButton(label: kind.name, kind: kind, onPressed: () {}),
                  ],
                ),
              ),
            ),
            brightness: b,
            style: style,
          );
          await expectLater(t, meetsGuideline(textContrastGuideline));
          handle.dispose();
        }, skip: !Platform.isMacOS);
      }

      testWidgets('dialogs, sheets and toasts keep the design', (t) async {
        late BuildContext context;
        await pumpSu(
          t,
          Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
          style: style,
        );
        final seen = <SuStyle>[];
        Widget probe() => Builder(
          builder: (c) {
            seen.add(SuTheme.styleOf(c));
            return const Text('probe');
          },
        );
        unawaited(showSuDialog<void>(context, builder: (_) => probe()));
        await t.pumpAndSettle();
        Navigator.of(context).pop();
        await t.pumpAndSettle();
        unawaited(
          showSuSheet<void>(context, title: 'Sheet', builder: (_) => probe()),
        );
        await t.pumpAndSettle();
        Navigator.of(context).pop();
        await t.pumpAndSettle();
        final dismiss = showSuToast(context, 'Saved');
        await t.pump();
        expect(SuTheme.styleOf(t.element(find.text('Saved'))), same(style));
        dismiss();
        expect(seen, everyElement(same(style)));
        expect(seen.length, greaterThanOrEqualTo(2));
        await t.pumpAndSettle(const Duration(seconds: 10));
      });
    });
  }
}
