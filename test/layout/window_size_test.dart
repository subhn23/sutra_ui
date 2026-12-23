import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

void main() {
  group('WindowSize.fromWidth', () {
    final cases = {
      0.0: WindowSize.compact,
      320.0: WindowSize.compact,
      599.9: WindowSize.compact,
      600.0: WindowSize.medium,
      839.9: WindowSize.medium,
      840.0: WindowSize.expanded,
      1920.0: WindowSize.expanded,
    };
    cases.forEach((w, expected) {
      test('$w -> $expected', () => expect(WindowSize.fromWidth(w), expected));
    });
  });

  test('isAtLeast orders compact < medium < expanded', () {
    expect(WindowSize.expanded.isAtLeast(WindowSize.medium), isTrue);
    expect(WindowSize.medium.isAtLeast(WindowSize.medium), isTrue);
    expect(WindowSize.compact.isAtLeast(WindowSize.medium), isFalse);
  });

  testWidgets('WindowSize.of reads the current MediaQuery width', (t) async {
    WindowSize? seen;
    Future<void> at(double w) async {
      t.view.physicalSize = Size(w, 800);
      t.view.devicePixelRatio = 1;
      await t.pumpWidget(
        SuApp(
          home: Builder(
            builder: (c) {
              seen = WindowSize.of(c);
              return const SizedBox();
            },
          ),
        ),
      );
    }

    addTearDown(t.view.reset);
    await at(400);
    expect(seen, WindowSize.compact);
    await at(700);
    expect(seen, WindowSize.medium);
    await at(1200);
    expect(seen, WindowSize.expanded);
  });

  test('spacing scale is a strictly increasing 4-pt scale', () {
    const s = [
      SuSpace.s1,
      SuSpace.s2,
      SuSpace.s3,
      SuSpace.s4,
      SuSpace.s5,
      SuSpace.s6,
      SuSpace.s7,
      SuSpace.s8,
    ];
    for (var i = 1; i < s.length; i++) {
      expect(s[i], greaterThan(s[i - 1]));
    }
    expect(s.every((v) => v % 4 == 0), isTrue);
  });
}
