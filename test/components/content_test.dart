import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('skeleton holds still with reduced motion', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpSu(t, const SuSkeleton(width: 100));
    expect(t.hasRunningAnimations, isFalse);
  });

  testWidgets('avatar group counts the overflow', (t) async {
    await pumpSu(t, const SuAvatarGroup(names: ['A B', 'C D', 'E F'], max: 2));
    expect(find.byType(SuAvatar), findsNWidgets(2));
    expect(find.text('+1'), findsOneWidget);
  });

  testWidgets('persona shows name and detail', (t) async {
    await pumpSu(t, const SuPersona(name: 'Asha Rao', detail: 'Admin'));
    expect(find.text('AR'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
  });

  testWidgets('image shows the error state for bad data', (t) async {
    await t.runAsync(() async {
      await pumpSu(
        t,
        SuImage(
          image: MemoryImage(Uint8List.fromList([1, 2, 3])),
          semanticLabel: 'Logo',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await t.pump();
    expect(find.bySemanticsLabel('Logo'), findsOneWidget);
    expect(find.byType(Icon), findsOneWidget);
  });

  testWidgets('carousel moves by button and arrow key', (t) async {
    await pumpSu(
      t,
      const SuCarousel(items: [Text('one'), Text('two'), Text('three')]),
    );
    await t.tap(find.bySemanticsLabel('Next slide'));
    await t.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect(find.text('3 / 3'), findsOneWidget);
  });

  testWidgets('stepper opens the chosen step', (t) async {
    await pumpSu(
      t,
      Host<int>(
        initial: 0,
        builder: (v, set) => SuStepper(
          current: v,
          onStep: set,
          steps: const [
            SuStep(title: 'First', content: Text('one')),
            SuStep(title: 'Second', content: Text('two')),
          ],
        ),
      ),
    );
    await t.tap(find.text('Second'));
    await t.pump();
    expect(find.text('two'), findsOneWidget);
    expect(find.text('one'), findsNothing);
  });

  testWidgets('reorderable list reorders by drag', (t) async {
    var order = ['a', 'b', 'c'];
    await pumpSu(
      t,
      Host<List<String>>(
        initial: order,
        builder: (v, set) => SuReorderableList(
          items: v,
          onReorder: (next) {
            order = next;
            set(next);
          },
        ),
      ),
    );
    final grip = t.getCenter(find.byType(ReorderableDragStartListener).first);
    final drag = await t.startGesture(grip);
    await t.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(const Offset(0, 12));
      await t.pump(const Duration(milliseconds: 20));
    }
    await drag.up();
    await t.pumpAndSettle();
    expect(order.first, isNot('a'));
    expect(order.toSet(), {'a', 'b', 'c'});
  });

  testWidgets('scrollbar is square', (t) async {
    await pumpSu(
      t,
      const SuScrollbar(child: SingleChildScrollView(child: Text('x'))),
    );
    final bar = t.widget<RawScrollbar>(find.byType(RawScrollbar).first);
    expect(bar.radius, Radius.zero);
  });

  for (final physics in const <ScrollPhysics>[
    AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
    AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
  ]) {
    testWidgets('pull to refresh with ${physics.parent}', (t) async {
      var n = 0;
      await pumpSu(
        t,
        SuRefresh(
          onRefresh: () async => n++,
          child: ListView(physics: physics, children: const [Text('row')]),
        ),
      );
      await t.drag(find.text('row'), const Offset(0, 40));
      await t.pumpAndSettle();
      expect(n, 0, reason: 'too short a pull');
      await t.drag(find.text('row'), const Offset(0, 300));
      await t.pumpAndSettle();
      expect(n, 1);
    });
  }

  testWidgets('paginated table pages through rows', (t) async {
    await pumpSu(
      t,
      SuPaginatedTable(
        columns: const ['N'],
        rows: [
          for (var i = 0; i < 5; i++) ['row $i'],
        ],
        pageSize: 2,
      ),
    );
    expect(find.text('1-2 of 5'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Next page'));
    await t.pump();
    await t.tap(find.bySemanticsLabel('Next page'));
    await t.pump();
    expect(find.text('row 4'), findsOneWidget);
    expect(find.text('5-5 of 5'), findsOneWidget);
  });
}
