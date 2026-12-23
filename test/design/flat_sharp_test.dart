import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

/// The design rule: sharp, flat, bordered. No rounded corners, no shadows, no
/// circles, no clipping to rounded shapes. This is what keeps the language
/// from drifting back towards soft, Material-style UI.
void _expectFlatAndSharp(WidgetTester t) {
  for (final e in t.allElements) {
    final w = e.widget;
    if (w is DecoratedBox) {
      final d = w.decoration;
      if (d is BoxDecoration) {
        expect(
          d.borderRadius == null || d.borderRadius == BorderRadius.zero,
          isTrue,
          reason: 'rounded corners in ${e.debugGetCreatorChain(4)}',
        );
        expect(
          d.shape,
          BoxShape.rectangle,
          reason: 'non-rectangular shape in ${e.debugGetCreatorChain(4)}',
        );
        expect(
          d.boxShadow == null || d.boxShadow!.isEmpty,
          isTrue,
          reason: 'shadow in ${e.debugGetCreatorChain(4)}',
        );
      }
    }
    expect(w, isNot(isA<ClipRRect>()));
    expect(w, isNot(isA<ClipOval>()));
    expect(w, isNot(isA<PhysicalModel>()));
    expect(w, isNot(isA<PhysicalShape>()));
  }
}

Widget _everything() => SingleChildScrollView(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final k in SuButtonKind.values) ...[
        SuButton(
          label: k.name,
          kind: k,
          icon: const IconData(0xe000),
          onPressed: () {},
        ),
        SuButton(label: 'off ${k.name}', kind: k, onPressed: null),
      ],
      const SuCard(child: Text('card')),
      SuSwitchTile(label: 'on', value: true, onChanged: (_) {}),
      SuSwitchTile(label: 'off', value: false, onChanged: (_) {}),
      SizedBox(
        width: 300,
        child: SuSlider(value: 30, min: 0, max: 100, onChanged: (_) {}),
      ),
      SuSegmented<int>(
        options: const {1: 'One', 2: 'Two'},
        value: 1,
        onChanged: (_) {},
      ),
      const SizedBox(
        width: 300,
        child: SuMeter(segments: 4, filled: 2, color: Color(0xFF198038)),
      ),
      const SuSelectableText('secret'),
    ],
  ),
);

void main() {
  for (final b in Brightness.values) {
    testWidgets('every widget is sharp and flat in ${b.name}', (t) async {
      t.view.physicalSize = const Size(900, 1600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(SuApp(brightness: b, home: _everything()));
      _expectFlatAndSharp(t);
    });

    testWidgets('focus and hover states stay flat in ${b.name}', (t) async {
      await t.pumpWidget(
        SuApp(
          brightness: b,
          home: Center(
            child: SuButton(label: 'Go', onPressed: () {}),
          ),
        ),
      );
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(t.getCenter(find.text('Go')));
      await t.pump();
      _expectFlatAndSharp(t);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      _expectFlatAndSharp(t);
      await mouse.down(t.getCenter(find.text('Go')));
      await t.pump();
      _expectFlatAndSharp(t);
      await mouse.up();
    });

    for (final w in [390.0, 700.0, 1280.0]) {
      testWidgets('adaptive scaffold is flat at ${w.toInt()}px in ${b.name}', (
        t,
      ) async {
        t.view.physicalSize = Size(w, 900);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(
          SuApp(
            brightness: b,
            home: SuAdaptiveScaffold(
              destinations: const [
                SuDestination(label: 'A', icon: IconData(0xe000)),
                SuDestination(label: 'B', icon: IconData(0xe001)),
              ],
              selectedIndex: 0,
              onSelected: (_) {},
              sidebarHeader: const Text('Brand'),
              body: const SizedBox(),
            ),
          ),
        );
        _expectFlatAndSharp(t);
      });
    }
  }

  test('typography is IBM Plex', () {
    expect(SuType.sans, 'packages/sutra_ui/IBMPlexSans');
    expect(SuType.mono, 'packages/sutra_ui/IBMPlexMono');
  });

  test('radii are all zero', () {
    expect(SuRadius.none, BorderRadius.zero);
  });
}
