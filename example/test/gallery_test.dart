import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_gallery/gallery_app.dart';
import 'package:sutra_gallery/pages/page_frame.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'load_fonts.dart';

Future<void> _pump(
  WidgetTester t,
  Size size, {
  Brightness? brightness = Brightness.light,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(GalleryApp(initialBrightness: brightness));
  await t.pumpAndSettle();
}

Future<void> _go(WidgetTester t, String label) async {
  // Some pages animate forever (spinners), so settle by pumping frames.
  await t.ensureVisible(find.text(label).first);
  await t.pump();
  await t.tap(find.text(label).first);
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
}

final _pageScroll = find
    .descendant(of: find.byType(PageFrame), matching: find.byType(Scrollable))
    .first;

const sizes = {
  'phone': Size(390, 844),
  'tablet': Size(768, 1024),
  'desktop': Size(1280, 800),
};

void main() {
  setUpAll(loadSutraFonts);

  for (final entry in sizes.entries) {
    group('on a ${entry.key}', () {
      for (final section in [
        'Foundations',
        'Appearance',
        'Controls',
        'Inputs',
        'Feedback',
        'Content',
        'Layout',
        'Widget map',
      ]) {
        for (final b in Brightness.values) {
          testWidgets('$section renders in ${b.name} without errors', (
            t,
          ) async {
            await _pump(t, entry.value, brightness: b);
            await _go(t, section);
            expect(find.text(section), findsWidgets);
            expect(t.takeException(), isNull);
          });
        }
      }
    });
  }

  testWidgets('starts on Foundations and shows the window size readout', (
    t,
  ) async {
    await _pump(t, sizes['desktop']!);
    expect(find.byKey(const Key('window-size')), findsOneWidget);
    expect(find.textContaining('expanded'), findsOneWidget);
    await _pump(t, sizes['phone']!);
    expect(find.textContaining('compact'), findsOneWidget);
  });

  testWidgets('theme switch changes the active colours', (t) async {
    await _pump(t, sizes['desktop']!);
    SuColors read() =>
        SuTheme.of(t.element(find.byKey(const Key('window-size'))));
    expect(read(), SuColors.light);
    await t.tap(find.byKey(const Key('theme-dark')));
    await t.pumpAndSettle();
    expect(read(), SuColors.dark);
    await t.tap(find.byKey(const Key('theme-light')));
    await t.pumpAndSettle();
    expect(read(), SuColors.light);
  });

  testWidgets('foundations lists every colour token with its hex value', (
    t,
  ) async {
    await _pump(t, sizes['desktop']!);
    for (final name in [
      'background',
      'layer',
      'layerRaised',
      'border',
      'text',
      'textSubtle',
      'accent',
      'onAccent',
      'positive',
      'notice',
      'negative',
    ]) {
      expect(find.byKey(Key('swatch-$name')), findsOneWidget, reason: name);
    }
    expect(find.textContaining('#'), findsWidgets);
  });

  group('controls page', () {
    testWidgets('slider updates its readout', (t) async {
      await _pump(t, sizes['desktop']!);
      await _go(t, 'Controls');
      await t.scrollUntilVisible(
        find.byKey(const Key('demo-slider')),
        200,
        scrollable: _pageScroll,
      );
      t.widget<SuSlider>(find.byKey(const Key('demo-slider'))).onChanged(72);
      await t.pump();
      expect(find.text('72'), findsOneWidget);
    });

    testWidgets('switch toggles its On/Off label', (t) async {
      await _pump(t, sizes['desktop']!);
      await _go(t, 'Controls');
      expect(find.text('Switch is off'), findsOneWidget);
      await t.tap(find.byKey(const Key('demo-switch')));
      await t.pump();
      expect(find.text('Switch is on'), findsOneWidget);
    });

    testWidgets('segmented control reports the selection', (t) async {
      await _pump(t, sizes['desktop']!);
      await _go(t, 'Controls');
      await t.scrollUntilVisible(
        find.text('Weekly'),
        200,
        scrollable: _pageScroll,
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Weekly'));
      await t.pump();
      expect(find.text('Selected: Weekly'), findsOneWidget);
    });

    testWidgets('button counter increments', (t) async {
      await _pump(t, sizes['desktop']!);
      await _go(t, 'Controls');
      await t.tap(find.byKey(const Key('demo-button')));
      await t.tap(find.byKey(const Key('demo-button')));
      await t.pump();
      expect(find.text('Pressed 2 times'), findsOneWidget);
    });
  });

  group('layout page (two-pane)', () {
    testWidgets('desktop shows list and detail together', (t) async {
      await _pump(t, sizes['desktop']!);
      await _go(t, 'Layout');
      expect(find.byKey(const Key('item-0')), findsOneWidget);
      expect(find.text('Select an item'), findsOneWidget);
      await t.tap(find.byKey(const Key('item-2')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('item-0')), findsOneWidget);
      expect(find.text('Detail for Item 3'), findsOneWidget);
    });

    testWidgets('phone shows one pane and Back returns to the list', (t) async {
      await _pump(t, sizes['phone']!);
      await _go(t, 'Layout');
      await t.tap(find.byKey(const Key('item-1')));
      await t.pumpAndSettle();
      expect(find.text('Detail for Item 2'), findsOneWidget);
      expect(find.byKey(const Key('item-0')), findsNothing);
      await t.tap(find.byKey(const Key('back')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('item-0')), findsOneWidget);
    });
  });
}
