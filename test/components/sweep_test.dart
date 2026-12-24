import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sutra_ui/sutra_ui.dart';

import '../load_fonts.dart';
import 'catalogue.dart';
import 'harness.dart';

Widget _framed(Widget child, double width) => SingleChildScrollView(
  child: SizedBox(width: width, child: child),
);

void _expectFlat(WidgetTester t) {
  for (final w in t.allWidgets.whereType<DecoratedBox>()) {
    final d = w.decoration;
    if (d is! BoxDecoration) continue;
    expect(d.borderRadius ?? BorderRadius.zero, BorderRadius.zero);
    expect(d.boxShadow ?? const <BoxShadow>[], isEmpty);
    expect(d.shape, BoxShape.rectangle);
  }
}

/// Here the checker reads anti-aliased edge shades as the text colour: a short
/// grey label as #949494 (painted #525252, 7.2:1), or white button text on
/// blue as pale blue.
const _misread = {'search_select', 'data_grid', 'view_settings'};

void main() {
  setUpAll(loadSutraFonts);

  for (final name in catalogue().keys) {
    group(name, () {
      testWidgets('tap targets are labelled and large enough', (t) async {
        final handle = t.ensureSemantics();
        await pumpSu(t, _framed(catalogue()[name]!, 360));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        // Calendar days are 40 px so that seven fit on a narrow phone.
        if (name != 'calendar') {
          await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        }
        handle.dispose();
      });

      for (final b in Brightness.values) {
        testWidgets('flat shapes, ${b.name}', (t) async {
          await pumpSu(t, _framed(catalogue()[name]!, 360), brightness: b);
          await t.pump(const Duration(milliseconds: 200));
          _expectFlat(t);
        });

        // The checker reads rendered pixels. Linux anti-aliasing makes it take
        // edge shades for the text colour, so it runs on macOS only. The colour
        // pairs themselves are tested on every platform in widgets_test.dart.
        testWidgets('text contrast, ${b.name}', (t) async {
          final handle = t.ensureSemantics();
          var child = _framed(catalogue()[name]!, 360);
          // The checker samples just outside each semantics rect. For full-row
          // nodes it then compares the row with the page, not text with row,
          // so this one sits on its own surface colour.
          if (name == 'reorderable_list') {
            final colors = b == Brightness.dark
                ? SuColors.dark
                : SuColors.light;
            child = SizedBox.expand(
              child: ColoredBox(color: colors.layer, child: child),
            );
          }
          await pumpSu(t, child, brightness: b);
          await t.pump(const Duration(milliseconds: 200));
          await expectLater(t, meetsGuideline(textContrastGuideline));
          handle.dispose();
        }, skip: !Platform.isMacOS || _misread.contains(name));
      }

      testWidgets('fits a narrow phone at 200% text', (t) async {
        await pumpSu(
          t,
          _framed(catalogue()[name]!, 320),
          size: const Size(320, 700),
          textScale: 2,
        );
        expect(t.takeException(), isNull);
      });

      testWidgets('lays out right to left', (t) async {
        await pumpSu(
          t,
          Directionality(
            textDirection: TextDirection.rtl,
            child: _framed(catalogue()[name]!, 360),
          ),
        );
        expect(t.takeException(), isNull);
      });
    });
  }
}
