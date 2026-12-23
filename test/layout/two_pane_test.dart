import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

Future<void> _pump(
  WidgetTester t,
  double width, {
  required bool showDetail,
  Widget? empty,
}) async {
  t.view.physicalSize = Size(width, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    SuApp(
      brightness: Brightness.light,
      home: SuTwoPane(
        list: const Text('LIST'),
        detail: const Text('DETAIL'),
        showDetail: showDetail,
        emptyDetail: empty,
      ),
    ),
  );
}

void main() {
  group('expanded (>= 840)', () {
    testWidgets('shows list and detail side by side', (t) async {
      await _pump(t, 1200, showDetail: true);
      expect(find.text('LIST'), findsOneWidget);
      expect(find.text('DETAIL'), findsOneWidget);
    });

    testWidgets('shows the empty placeholder when nothing is selected', (
      t,
    ) async {
      await _pump(t, 1200, showDetail: false, empty: const Text('PICK ONE'));
      expect(find.text('LIST'), findsOneWidget);
      expect(find.text('PICK ONE'), findsOneWidget);
      expect(find.text('DETAIL'), findsNothing);
    });

    testWidgets('list pane keeps a fixed, readable width', (t) async {
      await _pump(t, 1200, showDetail: true);
      final w = t.getSize(find.byKey(const Key('su-pane-list'))).width;
      expect(w, inInclusiveRange(280, 420));
    });
  });

  for (final w in [400.0, 700.0]) {
    group('${w.toInt()}px (single pane)', () {
      testWidgets('shows only the list when nothing is selected', (t) async {
        await _pump(t, w, showDetail: false);
        expect(find.text('LIST'), findsOneWidget);
        expect(find.text('DETAIL'), findsNothing);
      });

      testWidgets('shows only the detail when an item is selected', (t) async {
        await _pump(t, w, showDetail: true);
        expect(find.text('DETAIL'), findsOneWidget);
        expect(find.text('LIST'), findsNothing);
      });
    });
  }
}
