import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('link activates by tap and by keyboard', (t) async {
    var n = 0;
    await pumpSu(t, SuLink(label: 'Docs', onPressed: () => n++));
    await t.tap(find.text('Docs'));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(n, 2);
  });

  testWidgets('breadcrumb links every item but the current one', (t) async {
    var home = 0;
    await pumpSu(
      t,
      SuBreadcrumb(
        items: [
          SuBreadcrumbItem('Home', onPressed: () => home++),
          const SuBreadcrumbItem('Vault'),
        ],
      ),
    );
    expect(find.byType(SuLink), findsOneWidget);
    await t.tap(find.text('Home'));
    expect(home, 1);
  });

  testWidgets('toolbar and page header show their content', (t) async {
    await pumpSu(
      t,
      const Column(
        children: [
          SuPageHeader(title: 'Items', subtitle: '3 saved'),
          SuToolbar(label: 'Format', children: [Text('Bold')]),
        ],
      ),
    );
    expect(find.text('3 saved'), findsOneWidget);
    expect(find.text('Bold'), findsOneWidget);
  });

  testWidgets('tree opens by tap and closes with the left arrow', (t) async {
    final picked = <String>[];
    await pumpSu(
      t,
      SuTree(
        onSelected: picked.add,
        nodes: const [
          SuTreeNode(
            id: 'a',
            label: 'Folder',
            children: [SuTreeNode(id: 'b', label: 'File')],
          ),
        ],
      ),
    );
    expect(find.text('File'), findsNothing);
    await t.tap(find.text('Folder'));
    await t.pump();
    expect(find.text('File'), findsOneWidget);
    expect(picked, ['a']);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pump();
    expect(find.text('File'), findsNothing);
  });
}
