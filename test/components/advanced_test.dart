import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'harness.dart';

const _people = [
  SuOption(1, 'Asha', group: 'Admin'),
  SuOption(2, 'Ravi', group: 'Staff'),
  SuOption(3, 'Meena', group: 'Admin'),
];

typedef _Row = (String, int);

List<SuColumn<_Row>> _columns() => [
  SuColumn(title: 'Name', text: (r) => r.$1, sortBy: (r) => r.$1),
  SuColumn(title: 'Uses', text: (r) => '${r.$2}', sortBy: (r) => r.$2),
];

const _rows = <_Row>[('Mail', 30), ('Bank', 9), ('Wifi', 100)];

/// The row names from top to bottom.
List<String> _order(WidgetTester t) {
  final found = ['Mail', 'Bank', 'Wifi']
    ..removeWhere((n) => find.text(n).evaluate().isEmpty);
  found.sort(
    (a, b) =>
        t.getTopLeft(find.text(a)).dy.compareTo(t.getTopLeft(find.text(b)).dy),
  );
  return found;
}

SuEvent _event(String id, int from, int to) => SuEvent(
  id: id,
  title: id,
  start: DateTime(2026, 12, 24, from),
  end: DateTime(2026, 12, 24, to),
);

void main() {
  group('search select', () {
    Widget single(List<SuOption<int>> Function() current) =>
        Host<List<SuOption<int>>>(
          initial: const [],
          builder: (v, set) => SuSearchSelect<int>(
            label: 'Owner',
            options: _people,
            selected: v,
            onChanged: set,
          ),
        );

    testWidgets('groups, filters, and picks by keyboard', (t) async {
      await pumpSu(t, single(() => const []));
      await t.tap(find.text('Select'));
      await t.pumpAndSettle();
      expect(
        t.getTopLeft(find.text('Meena')).dy,
        lessThan(t.getTopLeft(find.text('Ravi')).dy),
      );
      await t.enterText(find.byType(EditableText), 'a');
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(find.byType(EditableText), findsNothing);
      expect(find.text('Meena'), findsOneWidget);
    });

    testWidgets('unlisted text selects nothing', (t) async {
      await pumpSu(t, single(() => const []));
      await t.tap(find.text('Select'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(EditableText), 'zzz');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(find.text('No results'), findsOneWidget);
      expect(find.text('Select'), findsOneWidget);
    });

    testWidgets('multiple stays open and chips remove', (t) async {
      await pumpSu(
        t,
        Host<List<SuOption<int>>>(
          initial: const [],
          builder: (v, set) => SuSearchSelect<int>(
            label: 'Owner',
            multiple: true,
            options: _people,
            selected: v,
            onChanged: set,
          ),
        ),
      );
      await t.tap(find.text('Select'));
      await t.pumpAndSettle();
      await t.tap(find.text('Asha'));
      await t.pump();
      await t.tap(find.text('Ravi'));
      await t.pump();
      expect(find.text('2 selected'), findsOneWidget);
      await t.tap(find.text('Done'));
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel('Remove Asha'));
      await t.pump();
      expect(find.text('1 selected'), findsOneWidget);
    });

    testWidgets('async: debounces, drops stale answers, reports failure', (
      t,
    ) async {
      final asked = <String, Completer<List<SuOption<int>>>>{};
      await pumpSu(
        t,
        SuSearchSelect<int>(
          label: 'Owner',
          selected: const [],
          onChanged: (_) {},
          load: (q) => (asked[q] = Completer()).future,
        ),
      );
      await t.tap(find.text('Select'));
      await t.pump();
      await t.pump();
      expect(find.text('Loading…'), findsOneWidget);
      await t.enterText(find.byType(EditableText), 'r');
      await t.pump(const Duration(milliseconds: 100));
      await t.enterText(find.byType(EditableText), 'ra');
      await t.pump(const Duration(milliseconds: 300));
      expect(asked.keys, ['', 'ra']);
      asked['ra']!.complete(const [SuOption(2, 'Ravi')]);
      await t.pump();
      asked['']!.complete(const [SuOption(1, 'Asha')]);
      await t.pump();
      expect(find.text('Ravi'), findsOneWidget);
      expect(find.text('Asha'), findsNothing);
      await t.enterText(find.byType(EditableText), 'x');
      await t.pump(const Duration(milliseconds: 300));
      expect(asked.keys, ['', 'ra', 'x']);
      asked['x']!.completeError(Exception('offline'));
      // The failure arrives a turn later than a value does.
      await t.pump();
      await t.pump();
      expect(find.text('Could not load results'), findsOneWidget);
    });
  });

  group('data grid', () {
    testWidgets('sorts ascending, descending, then not at all', (t) async {
      await pumpSu(t, SuDataGrid<_Row>(columns: _columns(), rows: _rows));
      expect(_order(t), ['Mail', 'Bank', 'Wifi']);
      await t.tap(find.text('Uses'));
      await t.pump();
      expect(_order(t), ['Bank', 'Mail', 'Wifi'], reason: 'numeric order');
      await t.tap(find.text('Uses'));
      await t.pump();
      expect(_order(t), ['Wifi', 'Mail', 'Bank']);
      await t.tap(find.text('Uses'));
      await t.pump();
      expect(_order(t), ['Mail', 'Bank', 'Wifi']);
    });

    testWidgets('filters, selects and selects the page', (t) async {
      var picked = <_Row>{};
      await pumpSu(
        t,
        Host<Set<_Row>>(
          initial: const {},
          builder: (v, set) => SuDataGrid<_Row>(
            columns: _columns(),
            rows: _rows,
            filterable: true,
            pageSize: 2,
            selected: v,
            onSelected: (next) {
              picked = next;
              set(next);
            },
          ),
        ),
      );
      await t.tap(find.bySemanticsLabel('Select all rows on this page'));
      await t.pump();
      expect(picked, {_rows[0], _rows[1]});
      await t.tap(find.bySemanticsLabel('Next page'));
      await t.pump();
      await t.tap(find.bySemanticsLabel('Select Wifi'));
      await t.pump();
      expect(picked.length, 3);
      await t.enterText(find.byType(EditableText), 'ban');
      await t.pump();
      expect(_order(t), ['Bank']);
      expect(picked.length, 3, reason: 'filtering keeps the selection');
    });

    testWidgets('pinned column stays while the rest scroll', (t) async {
      await pumpSu(
        t,
        SizedBox(
          width: 360,
          child: SuDataGrid<_Row>(
            rows: _rows,
            columns: [
              SuColumn(title: 'Name', text: (r) => r.$1, pinned: true),
              SuColumn(title: 'A', text: (r) => 'a', width: 200),
              SuColumn(title: 'B', text: (r) => 'b', width: 200),
            ],
          ),
        ),
      );
      final name = t.getTopLeft(find.text('Name')).dx;
      final b = t.getTopLeft(find.text('B')).dx;
      await t.drag(find.text('A'), const Offset(-150, 0));
      await t.pumpAndSettle();
      expect(t.getTopLeft(find.text('Name')).dx, name);
      expect(t.getTopLeft(find.text('B')).dx, lessThan(b));
    });
  });

  group('event calendar', () {
    final day = DateTime(2026, 12, 24);

    test('overlapping events share the width, others do not', () {
      final lanes = {
        for (final l in suLayoutDay([
          _event('a', 9, 11),
          _event('b', 10, 12),
          _event('c', 11, 12),
          _event('d', 14, 15),
        ], day))
          l.event.id: (l.lane, l.lanes),
      };
      expect(lanes, {'a': (0, 2), 'b': (1, 2), 'c': (0, 2), 'd': (0, 1)});
    });

    test('an event over midnight is clipped to each day', () {
      final night = SuEvent(
        id: 'n',
        title: 'n',
        start: DateTime(2026, 12, 24, 23),
        end: DateTime(2026, 12, 25, 1),
      );
      expect(suLayoutDay([night], day).single.to, 24 * 60);
      final next = suLayoutDay([night], DateTime(2026, 12, 25)).single;
      expect((next.from, next.to), (0, 60));
      expect(night.occursOn(DateTime(2026, 12, 26)), isFalse);
    });

    testWidgets('pages, switches view and reports taps', (t) async {
      final tapped = <String>[];
      var date = day;
      var view = SuCalendarView.month;
      await pumpSu(
        t,
        StatefulBuilder(
          builder: (context, set) => SuEventCalendar(
            events: [_event('Standup', 9, 10)],
            date: date,
            view: view,
            onDateChanged: (d) => set(() => date = d),
            onViewChanged: (v) => set(() => view = v),
            onEventTap: (e) => tapped.add(e.id),
          ),
        ),
      );
      await t.tap(find.text('Standup'));
      expect(tapped, ['Standup']);
      await t.tap(find.bySemanticsLabel('Next month'));
      await t.pump();
      expect(find.text('January 2027'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('Previous month'));
      await t.pump();
      await t.tap(find.bySemanticsLabel('24 December 2026, 1 event'));
      await t.pumpAndSettle();
      expect(view, SuCalendarView.day);
      expect(find.text('09:00'), findsOneWidget);
      expect(find.text('Standup'), findsOneWidget);
    });

    testWidgets('week view opens with the chosen day in view', (t) async {
      await pumpSu(
        t,
        SizedBox(
          width: 360,
          child: SuEventCalendar(
            events: [_event('Standup', 9, 10)],
            date: day,
            view: SuCalendarView.week,
            onDateChanged: (_) {},
            onViewChanged: (_) {},
          ),
        ),
      );
      expect(t.getRect(find.text('Thu 24')).right, lessThanOrEqualTo(360));
      expect(t.getRect(find.text('Thu 24')).left, greaterThanOrEqualTo(0));
    });
  });
}
