// Golden images differ between operating systems, so they are generated and
// checked on macOS only. Update with: flutter test --update-goldens test/golden
@Tags(['golden'])
library;

import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

import '../components/catalogue.dart';
import '../components/harness.dart';
import '../load_fonts.dart';

void main() {
  setUpAll(loadSutraFonts);

  for (final name in catalogue().keys) {
    for (final b in Brightness.values) {
      testWidgets('$name ${b.name}', (t) async {
        const key = Key('golden');
        await pumpSu(
          t,
          RepaintBoundary(
            key: key,
            child: Builder(
              builder: (context) => Container(
                width: 360,
                color: SuTheme.of(context).background,
                padding: const EdgeInsets.all(SuSpace.s4),
                child: catalogue()[name],
              ),
            ),
          ),
          brightness: b,
        );
        await t.pump(const Duration(milliseconds: 300));
        await expectLater(
          find.byKey(key),
          matchesGoldenFile('images/${name}_${b.name}.png'),
        );
      }, skip: !Platform.isMacOS);
    }
  }
}
