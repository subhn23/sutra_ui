import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

import '../load_fonts.dart';

const _dests = [
  SuDestination(label: 'Home', icon: IconData(0xe000)),
  SuDestination(label: 'Search', icon: IconData(0xe001)),
  SuDestination(label: 'Settings', icon: IconData(0xe002)),
];

Future<void> _pump(
  WidgetTester t,
  double width, {
  int selected = 0,
  ValueChanged<int>? onSelected,
}) async {
  t.view.physicalSize = Size(width, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    SuApp(
      brightness: Brightness.light,
      home: SuAdaptiveScaffold(
        destinations: _dests,
        selectedIndex: selected,
        onSelected: onSelected ?? (_) {},
        sidebarHeader: const Text('Brand'),
        body: Text('Body $selected', key: const Key('body')),
      ),
    ),
  );
}

void main() {
  group('with real fonts', realFontTests);

  testWidgets('compact: bottom bar only', (t) async {
    await _pump(t, 400);
    expect(find.byKey(const Key('su-nav-bottom')), findsOneWidget);
    expect(find.byKey(const Key('su-nav-rail')), findsNothing);
    expect(find.byKey(const Key('su-nav-sidebar')), findsNothing);
    expect(find.text('Brand'), findsNothing);
  });

  testWidgets('compact: the keyboard pushes the body up and hides the bar', (
    t,
  ) async {
    t.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(t.view.resetViewInsets);
    await _pump(t, 400);
    expect(find.byKey(const Key('su-nav-bottom')), findsNothing);
    final bottom = t.getBottomLeft(find.byKey(const Key('body'))).dy;
    expect(bottom, lessThanOrEqualTo(900 - 300));
  });

  testWidgets('expanded: the keyboard pads the body but keeps the sidebar', (
    t,
  ) async {
    t.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(t.view.resetViewInsets);
    await _pump(t, 1200);
    expect(find.byKey(const Key('su-nav-sidebar')), findsOneWidget);
  });

  testWidgets('medium: icon rail with labels, no header', (t) async {
    await _pump(t, 700);
    expect(find.byKey(const Key('su-nav-rail')), findsOneWidget);
    expect(find.byKey(const Key('su-nav-bottom')), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Brand'), findsNothing);
  });

  testWidgets('expanded: full sidebar with header', (t) async {
    await _pump(t, 1200);
    expect(find.byKey(const Key('su-nav-sidebar')), findsOneWidget);
    expect(find.text('Brand'), findsOneWidget);
  });

  for (final w in [400.0, 700.0, 1200.0]) {
    testWidgets('at ${w.toInt()}px the body shows and taps select', (t) async {
      int? picked;
      await _pump(t, w, onSelected: (i) => picked = i);
      expect(find.byKey(const Key('body')), findsOneWidget);
      await t.tap(find.text('Settings'));
      expect(picked, 2);
    });
  }

  testWidgets('the selected destination is exposed to accessibility', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await _pump(t, 400, selected: 1);
    expect(
      t.getSemantics(find.bySemanticsLabel('Search')),
      matchesSemantics(
        label: 'Search',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
        hasFocusAction: false,
        isFocusable: false,
        hasEnabledState: false,
        isEnabled: false,
      ),
    );
    handle.dispose();
  });

  for (final w in [400.0, 700.0, 1200.0]) {
    testWidgets('exactly one selection indicator bar at ${w.toInt()}px', (
      t,
    ) async {
      await _pump(t, w, selected: 1);
      expect(find.byKey(const Key('su-nav-indicator')), findsOneWidget);
      // The bar sits inside the selected destination, not another one.
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text('Search'),
            matching: find.byType(GestureDetector),
          ),
          matching: find.byKey(const Key('su-nav-indicator')),
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets(
    'seven destinations scroll in the bottom bar instead of overflowing',
    (t) async {
      t.view.physicalSize = const Size(360, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final many = [
        for (var i = 0; i < 7; i++)
          SuDestination(label: 'Dest $i', icon: const IconData(0xe000)),
      ];
      int? picked;
      await t.pumpWidget(
        SuApp(
          brightness: Brightness.light,
          home: SuAdaptiveScaffold(
            destinations: many,
            selectedIndex: 0,
            onSelected: (i) => picked = i,
            body: const SizedBox(),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      await t.scrollUntilVisible(
        find.text('Dest 6'),
        100,
        scrollable: find.descendant(
          of: find.byKey(const Key('su-nav-bottom')),
          matching: find.byType(Scrollable),
        ),
      );
      await t.tap(find.text('Dest 6'));
      expect(picked, 6);
    },
  );

  testWidgets('resizing the window swaps layouts without losing state', (
    t,
  ) async {
    await _pump(t, 400, selected: 2);
    expect(find.byKey(const Key('su-nav-bottom')), findsOneWidget);
    await _pump(t, 1200, selected: 2);
    expect(find.byKey(const Key('su-nav-sidebar')), findsOneWidget);
    expect(find.text('Body 2'), findsOneWidget);
  });
}

void realFontTests() {
  setUpAll(loadSutraFonts);

  const long = [
    SuDestination(label: 'Authenticator', icon: IconData(0xe000)),
    SuDestination(label: 'Foundations', icon: IconData(0xe001)),
    SuDestination(label: 'Settings', icon: IconData(0xe002)),
  ];

  for (final w in [360.0, 700.0, 1200.0]) {
    testWidgets('long labels are never truncated at ${w.toInt()}px', (t) async {
      t.view.physicalSize = Size(w, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        SuApp(
          brightness: Brightness.light,
          home: SuAdaptiveScaffold(
            destinations: long,
            selectedIndex: 0,
            onSelected: (_) {},
            body: const SizedBox(),
          ),
        ),
      );
      for (final d in long) {
        final paragraph = t.renderObject<RenderParagraph>(find.text(d.label));
        expect(paragraph.didExceedMaxLines, isFalse, reason: d.label);
      }
    });
  }
}
