import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'harness.dart';

Widget _opener(String label, void Function(BuildContext) open) => Builder(
  builder: (context) => SuButton(label: label, onPressed: () => open(context)),
);

void main() {
  testWidgets('popover closes on Escape and on outside tap', (t) async {
    await pumpSu(
      t,
      SuPopover(
        contentBuilder: (_, _) => const Text('Inside'),
        anchorBuilder: (_, toggle, _) =>
            SuButton(label: 'Open', onPressed: toggle),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(find.text('Inside'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.text('Inside'), findsNothing);
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(700, 800));
    await t.pumpAndSettle();
    expect(find.text('Inside'), findsNothing);
  });

  testWidgets('menu: arrow keys move, Enter runs, disabled is inert', (
    t,
  ) async {
    final ran = <String>[];
    await pumpSu(
      t,
      SuMenu(
        items: [
          SuMenuItem(label: 'Copy', onPressed: () => ran.add('copy')),
          SuMenuItem(label: 'Move', onPressed: () => ran.add('move')),
          const SuMenuItem(label: 'Delete', onPressed: null),
        ],
        anchorBuilder: (_, toggle, _) =>
            SuButton(label: 'Actions', onPressed: toggle),
      ),
    );
    await t.tap(find.text('Actions'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    expect(ran, isEmpty);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(ran, ['move']);
    expect(find.text('Copy'), findsNothing);
  });

  testWidgets('teaching popover dismisses', (t) async {
    await pumpSu(
      t,
      SuTeachingPopover(
        title: 'New',
        message: 'Try this',
        initiallyOpen: true,
        anchorBuilder: (_, toggle, _) =>
            SuButton(label: 'Help', onPressed: toggle),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Got it'));
    await t.pumpAndSettle();
    expect(find.text('Try this'), findsNothing);
  });

  for (final (name, open) in <(String, void Function(BuildContext))>[
    (
      'sheet',
      (c) => showSuSheet<void>(c, title: 'T', builder: (_) => const Text('B')),
    ),
    (
      'drawer',
      (c) => showSuDrawer<void>(c, title: 'T', builder: (_) => const Text('B')),
    ),
  ]) {
    testWidgets('$name opens, and closes by button and Escape', (t) async {
      await pumpSu(t, _opener('Open', open));
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();
      expect(find.text('B'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('Close'));
      await t.pumpAndSettle();
      expect(find.text('B'), findsNothing);
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(find.text('B'), findsNothing);
    });
  }

  testWidgets('command palette filters and Enter runs the match', (t) async {
    final ran = <String>[];
    await pumpSu(
      t,
      _opener(
        'Open',
        (c) => showSuCommandPalette(
          c,
          commands: [
            SuCommand(label: 'New item', onRun: () => ran.add('new')),
            SuCommand(label: 'Lock vault', onRun: () => ran.add('lock')),
          ],
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(EditableText), 'lock');
    await t.pump();
    expect(find.text('New item'), findsNothing);
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(ran, ['lock']);
  });
}
