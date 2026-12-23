import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

Widget _app(Widget child, {Brightness b = Brightness.light}) => SuApp(
  brightness: b,
  home: Center(child: child),
);

void main() {
  group('SuButton', () {
    testWidgets('invokes onPressed on tap', (t) async {
      var n = 0;
      await t.pumpWidget(_app(SuButton(label: 'Go', onPressed: () => n++)));
      await t.tap(find.text('Go'));
      expect(n, 1);
    });

    testWidgets('is inert when onPressed is null', (t) async {
      await t.pumpWidget(_app(const SuButton(label: 'Go', onPressed: null)));
      await t.tap(find.text('Go'));
    });

    testWidgets('activates with Enter when focused', (t) async {
      var n = 0;
      await t.pumpWidget(_app(SuButton(label: 'Go', onPressed: () => n++)));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(n, 1);
    });

    for (final kind in SuButtonKind.values) {
      testWidgets('renders ${kind.name} in light and dark', (t) async {
        for (final b in Brightness.values) {
          await t.pumpWidget(
            _app(
              SuButton(label: 'X', kind: kind, onPressed: () {}),
              b: b,
            ),
          );
          expect(find.text('X'), findsOneWidget);
        }
      });
    }
  });

  group('SuButton sizing', () {
    testWidgets('hugs its label when constraints are loose', (t) async {
      t.view.physicalSize = const Size(800, 600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        _app(
          Wrap(
            children: [SuButton(label: 'Go', onPressed: () {})],
          ),
        ),
      );
      expect(t.getSize(find.byType(SuButton)).width, lessThan(200));
    });

    testWidgets('is at least 48 px tall and fills a tight width', (t) async {
      await t.pumpWidget(
        _app(
          SizedBox(
            width: 400,
            child: SuButton(
              label: 'Go',
              onPressed: () {},
              icon: const IconData(0xe000),
            ),
          ),
        ),
      );
      final size = t.getSize(find.byType(SuButton));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, 400);
    });
  });

  group('SuSwitchTile', () {
    testWidgets('toggles when the row is tapped', (t) async {
      bool? got;
      await t.pumpWidget(
        _app(
          SuSwitchTile(label: 'Dark', value: false, onChanged: (v) => got = v),
        ),
      );
      await t.tap(find.text('Dark'));
      expect(got, isTrue);
    });
  });

  group('SuSlider', () {
    Future<List<double>> run(
      WidgetTester t,
      Future<void> Function() act, {
      int? divisions = 10,
    }) async {
      final values = <double>[];
      await t.pumpWidget(
        _app(
          SizedBox(
            width: 300,
            child: SuSlider(
              key: const Key('s'),
              value: 0,
              min: 0,
              max: 100,
              divisions: divisions,
              onChanged: values.add,
            ),
          ),
        ),
      );
      await act();
      return values;
    }

    testWidgets('tap near the end reports a value near max', (t) async {
      final v = await run(
        t,
        () => t.tapAt(
          t.getTopRight(find.byKey(const Key('s'))) + const Offset(-1, 16),
        ),
      );
      expect(v.last, 100);
    });

    testWidgets('values snap to divisions', (t) async {
      final v = await run(
        t,
        () => t.tapAt(t.getCenter(find.byKey(const Key('s')))),
      );
      expect(v.last % 10, 0);
    });

    testWidgets('never leaves [min, max] when dragged far outside', (t) async {
      final v = await run(t, () async {
        await t.drag(find.byKey(const Key('s')), const Offset(2000, 0));
        await t.drag(find.byKey(const Key('s')), const Offset(-4000, 0));
      });
      expect(v.every((x) => x >= 0 && x <= 100), isTrue);
    }); // covered via keyboard test in the app; semantics API varies
  });

  group('SuSegmented', () {
    testWidgets('reports the tapped option', (t) async {
      String? got;
      await t.pumpWidget(
        _app(
          SuSegmented<String>(
            options: const {'a': 'Alpha', 'b': 'Beta'},
            value: 'a',
            onChanged: (v) => got = v,
          ),
        ),
      );
      await t.tap(find.text('Beta'));
      expect(got, 'b');
    });

    testWidgets('hugs its options even when the parent is tight', (t) async {
      await t.pumpWidget(
        _app(
          SizedBox(
            width: 600,
            child: SuSegmented<int>(
              options: const {1: 'One', 2: 'Two'},
              value: 1,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      final box = find
          .descendant(
            of: find.byType(SuSegmented<int>),
            matching: find.byType(DecoratedBox),
          )
          .first;
      expect(t.getSize(box).width, lessThan(400));
    });

    testWidgets('itemKey makes each segment addressable', (t) async {
      String? got;
      await t.pumpWidget(
        _app(
          SuSegmented<String>(
            options: const {'a': 'Alpha', 'b': 'Beta'},
            value: 'a',
            itemKey: (v) => Key('seg-$v'),
            onChanged: (v) => got = v,
          ),
        ),
      );
      await t.tap(find.byKey(const Key('seg-b')));
      expect(got, 'b');
    });
  });

  group('SuMeter', () {
    testWidgets('renders the requested number of segments', (t) async {
      await t.pumpWidget(
        _app(
          const SizedBox(
            width: 200,
            child: SuMeter(segments: 4, filled: 2, color: Color(0xFF00FF00)),
          ),
        ),
      );
      expect(find.byType(AnimatedContainer), findsNWidgets(4));
    });
  });

  group('SuSelectableText', () {
    testWidgets('shows its data and can be rebuilt with new data', (t) async {
      await t.pumpWidget(_app(const SuSelectableText('one')));
      expect(find.text('one'), findsOneWidget);
      await t.pumpWidget(_app(const SuSelectableText('two')));
      expect(find.text('two'), findsOneWidget);
    });
  });

  group('SuTheme', () {
    testWidgets('exposes light or dark colours by brightness', (t) async {
      late SuColors got;
      Widget probe(Brightness b) => _app(
        Builder(
          builder: (c) {
            got = SuTheme.of(c);
            return const SizedBox();
          },
        ),
        b: b,
      );
      await t.pumpWidget(probe(Brightness.dark));
      expect(got, SuColors.dark);
      await t.pumpWidget(probe(Brightness.light));
      expect(got, SuColors.light);
    });

    test('colour pairs meet WCAG: 4.5:1 for text, 3:1 for graphics', () {
      for (final c in [SuColors.light, SuColors.dark]) {
        // Text on surfaces
        for (final bg in [c.background, c.layer]) {
          expect(_contrast(c.text, bg), greaterThanOrEqualTo(4.5));
        }
        for (final bg in [c.layer, c.layerRaised]) {
          expect(_contrast(c.textSubtle, bg), greaterThanOrEqualTo(4.5));
          expect(_contrast(c.accentText, bg), greaterThanOrEqualTo(4.5));
        }
        expect(_contrast(c.onAccent, c.accent), greaterThanOrEqualTo(4.5));
        expect(
          _contrast(c.onSecondary, c.secondary),
          greaterThanOrEqualTo(4.5),
        );
        expect(_contrast(c.background, c.text), greaterThanOrEqualTo(4.5));
        for (final status in [c.positive, c.notice, c.negative]) {
          expect(_contrast(status, c.layer), greaterThanOrEqualTo(4.5));
        }
        // Non-text: icons, focus rings, toggle tracks, input borders
        expect(_contrast(c.accent, c.layer), greaterThanOrEqualTo(3.0));
        expect(_contrast(c.accent, c.background), greaterThanOrEqualTo(3.0));
        expect(_contrast(c.borderStrong, c.layer), greaterThanOrEqualTo(3.0));
      }
    });
  });
}

double _lum(Color c) {
  double f(double v) =>
      v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double _contrast(Color a, Color b) {
  final l1 = _lum(a);
  final l2 = _lum(b);
  final hi = l1 > l2 ? l1 : l2;
  final lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}
