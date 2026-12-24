import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_gallery/gallery_app.dart';
import 'package:sutra_gallery/pages/components_page.dart';
import 'package:sutra_gallery/pages/page_frame.dart';
import 'package:sutra_gallery/widget_map.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'load_fonts.dart';

Future<void> _pump(WidgetTester t, {Size size = const Size(1280, 900)}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(const GalleryApp(initialBrightness: Brightness.light));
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

Future<void> _see(WidgetTester t, Finder f) async {
  await t.scrollUntilVisible(
    f,
    200,
    scrollable: find
        .descendant(
          of: find.byType(PageFrame),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await t.pump(const Duration(milliseconds: 300));
}

SuColors _theme(WidgetTester t) =>
    SuTheme.of(t.element(find.byKey(const Key('window-size'))));

void main() {
  setUpAll(loadSutraFonts);

  group('Appearance', () {
    testWidgets('picking a preset recolours the whole gallery live', (t) async {
      await _pump(t);
      final before = _theme(t).accent;
      await _go(t, 'Appearance');
      await t.tap(find.byKey(const Key('accent-orange')));
      await t.pumpAndSettle();
      expect(_theme(t).accent, isNot(before));
      expect(
        _theme(t),
        SuColors.forAccent(SuAccents.orange.seed, Brightness.light),
      );
    });

    testWidgets('the choice survives switching pages and dark mode', (t) async {
      await _pump(t);
      await _go(t, 'Appearance');
      await t.tap(find.byKey(const Key('accent-teal')));
      await t.pumpAndSettle();
      await _go(t, 'Controls');
      await t.tap(find.byKey(const Key('theme-dark')));
      await t.pumpAndSettle();
      expect(
        _theme(t),
        SuColors.forAccent(SuAccents.teal.seed, Brightness.dark),
      );
    });

    testWidgets('a custom hex colour can be applied', (t) async {
      await _pump(t);
      await _go(t, 'Appearance');
      await t.tap(find.byKey(const Key('accent-custom')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('accent-hex')), '#AA00FF');
      await t.pump();
      await t.tap(find.byKey(const Key('accent-apply')));
      await t.pumpAndSettle();
      expect(
        _theme(t),
        SuColors.forAccent(const Color(0xFFAA00FF), Brightness.light),
      );
    });

    testWidgets('Appearance shows the contrast of the current accent', (
      t,
    ) async {
      await _pump(t);
      await _go(t, 'Appearance');
      expect(find.byKey(const Key('accent-contrast')), findsOneWidget);
    });
  });

  group('Inputs page', () {
    testWidgets('has working text field, checkbox, radio, dropdown', (t) async {
      await _pump(t);
      await _go(t, 'Inputs');
      await t.enterText(find.byKey(const Key('demo-text')), 'hello');
      await t.pump();
      await _see(t, find.byKey(const Key('demo-checkbox')));
      await t.tap(find.byKey(const Key('demo-checkbox')));
      await t.pump();
      expect(find.byKey(const Key('su-check-mark')), findsOneWidget);
      await _see(t, find.byKey(const Key('demo-radio-b')));
      await t.tap(find.byKey(const Key('demo-radio-b')));
      await t.pump();
      await _see(t, find.byKey(const Key('demo-dropdown')));
      await t.tap(find.byKey(const Key('demo-dropdown')));
      await t.pumpAndSettle();
      expect(find.text('Weekly'), findsOneWidget);
    });
  });

  group('Feedback page', () {
    testWidgets('opens a dialog and shows a toast', (t) async {
      await _pump(t);
      await _go(t, 'Feedback');
      await _see(t, find.byKey(const Key('demo-open-dialog')));
      await t.tap(find.byKey(const Key('demo-open-dialog')));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Delete this item?'), findsOneWidget);
      await t.tap(find.text('Cancel'));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Delete this item?'), findsNothing);

      await _see(t, find.byKey(const Key('demo-show-toast')));
      await t.tap(find.byKey(const Key('demo-show-toast')));
      await t.pump();
      expect(find.text('Saved to vault'), findsOneWidget);
      await t.pump(const Duration(seconds: 5));
    });
  });

  group('Widget map', () {
    test('every Material widget group is covered, with honest statuses', () {
      expect(widgetMap.length, greaterThanOrEqualTo(60));
      for (final w in widgetMap) {
        expect(w.material, isNotEmpty);
        if (w.status == MapStatus.notProvided) {
          expect(w.note, isNotEmpty, reason: '${w.material} needs a reason');
        } else if (w.status == MapStatus.available) {
          expect(w.sutra, isNotNull, reason: w.material);
        }
      }
      final names = widgetMap.map((w) => w.material).toSet();
      expect(names.length, widgetMap.length, reason: 'no duplicates');
      for (final must in [
        'ElevatedButton',
        'TextField',
        'Checkbox',
        'Switch',
        'Slider',
        'AlertDialog',
        'SnackBar',
        'TabBar',
        'DataTable',
        'FloatingActionButton',
        'DropdownMenu',
        'DatePicker',
        'Drawer',
        'NavigationBar',
        'Chip',
        'Tooltip',
        'Card',
        'ListTile',
      ]) {
        expect(names, contains(must));
      }
    });

    testWidgets('renders all rows and filters by status', (t) async {
      await _pump(t);
      await _go(t, 'Widget map');
      expect(find.text('ElevatedButton'), findsOneWidget);
      await t.tap(find.byKey(const Key('map-filter-notProvided')));
      await t.pumpAndSettle();
      expect(find.text('FloatingActionButton'), findsOneWidget);
      expect(find.text('ElevatedButton'), findsNothing);
    });
  });

  group('Components', () {
    for (final size in const [Size(360, 740), Size(1280, 900)]) {
      testWidgets('every example renders at ${size.width}', (t) async {
        await _pump(t, size: size);
        await _go(t, 'Components');
        final list = find
            .descendant(
              of: find.byType(ComponentsPage),
              matching: find.byType(Scrollable),
            )
            .first;
        await t.scrollUntilVisible(
          find.text('paginated table'),
          400,
          scrollable: list,
          maxScrolls: 100,
        );
        expect(t.takeException(), isNull);
      });
    }
  });
}
