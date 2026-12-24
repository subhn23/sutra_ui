import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'harness.dart';

void main() {
  test('dates and times format', () {
    expect(suFormatDate(DateTime(2026, 12, 4)), '4 December 2026');
    expect(const SuTime(7, 5).toString(), '07:05');
  });

  testWidgets('calendar picks within range and pages months', (t) async {
    DateTime? picked;
    await pumpSu(
      t,
      SizedBox(
        width: 320,
        child: SuCalendar(
          selected: DateTime(2024, 2, 10),
          firstDate: DateTime(2024, 2, 5),
          lastDate: DateTime(2024, 3, 20),
          onChanged: (d) => picked = d,
        ),
      ),
    );
    expect(find.text('29'), findsOneWidget, reason: 'leap year');
    await t.tap(find.text('4'));
    expect(picked, isNull, reason: 'before firstDate');
    await t.tap(find.text('29'));
    expect(picked, DateTime(2024, 2, 29));
    await t.tap(find.bySemanticsLabel('Next month'));
    await t.pump();
    expect(find.text('March 2024'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Next month'), warnIfMissed: false);
    await t.pump();
    expect(find.text('March 2024'), findsOneWidget);
  });

  testWidgets('date picker opens, picks and closes', (t) async {
    await pumpSu(
      t,
      Host<DateTime?>(
        initial: DateTime(2026, 12, 1),
        builder: (v, set) => SuDatePicker(
          label: 'Expiry',
          value: v,
          firstDate: DateTime(2026),
          lastDate: DateTime(2027, 12, 31),
          onChanged: set,
        ),
      ),
    );
    await t.tap(find.text('1 December 2026'));
    await t.pumpAndSettle();
    await t.tap(find.text('24'));
    await t.pumpAndSettle();
    expect(find.text('24 December 2026'), findsOneWidget);
    expect(find.byType(SuCalendar), findsNothing);
  });

  testWidgets('time picker changes minutes in steps', (t) async {
    await pumpSu(
      t,
      Host<SuTime>(
        initial: const SuTime(9, 0),
        builder: (v, set) =>
            SuTimePicker(label: 'At', value: v, onChanged: set),
      ),
    );
    await t.tap(find.bySemanticsLabel('Increase At minute'));
    await t.pump();
    expect(find.text('At: 09:05'), findsOneWidget);
  });
}
