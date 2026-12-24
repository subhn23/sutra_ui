import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'harness.dart';

typedef _Row = (String, String, int);

const _rows = <_Row>[
  ('S01', 'Acme', 30),
  ('S02', 'Bharat', 9),
  ('S03', 'Cauvery', 100),
];

Comparable<Object?> _field(_Row r, String key) => switch (key) {
  'name' => r.$2,
  'size' => r.$3 > 20 ? 'large' : 'small',
  _ => r.$3,
};

Future<void> _type(WidgetTester t, String text) async {
  await t.enterText(find.byType(EditableText).first, text);
  await t.testTextInput.receiveAction(TextInputAction.done);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('empty state shows its text and action', (t) async {
    var n = 0;
    await pumpSu(
      t,
      SuEmptyState(
        kind: SuEmptyKind.error,
        title: 'Could not load',
        message: 'Check your connection.',
        actions: [SuButton(label: 'Retry', onPressed: () => n++)],
      ),
    );
    await t.tap(find.text('Retry'));
    expect(n, 1);
    expect(find.text('Check your connection.'), findsOneWidget);
  });

  test('view settings filter, sort and group', () {
    const v = SuViewSettings(
      sortBy: 'uses',
      descending: true,
      groupBy: 'size',
      filters: {
        'name': {'Acme', 'Bharat', 'Cauvery'},
        'size': {'large'},
      },
    );
    final groups = v.apply(_rows, _field);
    expect(groups.keys, ['large']);
    expect([for (final r in groups['large']!) r.$2], ['Cauvery', 'Acme']);
    expect(v.filterCount, 4);
    expect(const SuViewSettings().apply(_rows, _field)[''], _rows);
  });

  testWidgets('view settings dialog applies, resets and cancels', (t) async {
    final results = <SuViewSettings?>[];
    await pumpSu(
      t,
      Builder(
        builder: (context) => SuButton(
          label: 'Settings',
          onPressed: () async => results.add(
            await showSuViewSettings(
              context,
              value: const SuViewSettings(),
              sorts: const [SuViewField('name', 'Name')],
              filters: const [
                SuViewField('size', 'Size', values: ['large']),
              ],
            ),
          ),
        ),
      ),
      size: const Size(800, 1400),
    );
    Future<void> open() async {
      await t.tap(find.text('Settings'));
      await t.pumpAndSettle();
    }

    Future<void> press(String label) async {
      await t.tap(find.text(label));
      await t.pumpAndSettle();
    }

    await open();
    await press('Name');
    await press('Descending');
    await press('large');
    await press('Apply');
    expect(
      results.last,
      const SuViewSettings(
        sortBy: 'name',
        descending: true,
        filters: {
          'size': {'large'},
        },
      ),
    );
    await open();
    await press('Name');
    await press('Cancel');
    expect(results.last, isNull);
  });

  testWidgets('wizard validates, goes back and keeps input', (t) async {
    final check = <Completer<String?>>[];
    var finished = 0;
    await pumpSu(
      t,
      SuWizard(
        onFinish: () => finished++,
        steps: [
          SuWizardStep(
            title: 'Account',
            content: const SuTextField(label: 'Name'),
            validate: () => (check..add(Completer())).last.future,
          ),
          const SuWizardStep(title: 'Confirm', content: Text('Ready')),
        ],
      ),
    );
    await t.enterText(find.byType(EditableText), 'Asha');
    await t.tap(find.text('Next'));
    await t.pump();
    expect(find.text('Checking…'), findsOneWidget);
    check.last.complete('Name is taken');
    await t.pumpAndSettle();
    expect(find.text('Name is taken'), findsOneWidget);
    expect(find.text('Ready'), findsNothing);
    await t.tap(find.text('Next'));
    await t.pump();
    check.last.complete(null);
    await t.pumpAndSettle();
    expect(find.text('Ready'), findsOneWidget);
    await t.tap(find.text('Back'));
    await t.pumpAndSettle();
    expect(find.text('Asha'), findsOneWidget);
    await t.tap(find.text('Next'));
    await t.pump();
    check.last.complete(null);
    await t.pumpAndSettle();
    await t.tap(find.text('Finish'));
    await t.pumpAndSettle();
    expect(finished, 1);
  });

  Widget help(ValueChanged<_Row?> seen) => Host<_Row?>(
    initial: null,
    builder: (v, set) => SuValueHelp<_Row>(
      label: 'Supplier',
      rows: _rows,
      keyOf: (r) => r.$1,
      columns: [SuColumn(title: 'Name', text: (r) => r.$2)],
      value: v,
      onChanged: (r) {
        seen(r);
        set(r);
      },
    ),
  );

  testWidgets('value help accepts a known code only', (t) async {
    final seen = <_Row?>[];
    await pumpSu(t, help(seen.add));
    await _type(t, 's02');
    expect(seen.last, _rows[1]);
    expect(find.text('S02'), findsOneWidget);
    expect(find.text('Bharat'), findsOneWidget);
    await _type(t, 'S0');
    expect(seen.last, isNull, reason: 'the old record is dropped');
    expect(find.text('No Supplier with code S0'), findsOneWidget);
  });

  testWidgets('value help dialog searches and picks', (t) async {
    final seen = <_Row?>[];
    await pumpSu(t, help(seen.add));
    await t.tap(find.bySemanticsLabel('Search Supplier'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(EditableText).last, 'cauv');
    await t.pumpAndSettle();
    expect(find.text('Acme'), findsNothing);
    await t.tap(find.text('Cauvery'));
    await t.pumpAndSettle();
    expect(seen.last, _rows[2]);
    expect(find.text('S03'), findsOneWidget);
  });
}
