import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'harness.dart';

typedef _Row = (String, int);

void main() {
  test('a range orders its ends and counts both', () {
    final r = SuDateRange(DateTime(2026, 3, 30), DateTime(2026, 3, 28, 15));
    expect((r.start, r.end), (DateTime(2026, 3, 28), DateTime(2026, 3, 30)));
    expect(r.days, 3, reason: 'also across a daylight saving change');
    expect(r.contains(DateTime(2026, 3, 30, 23)), isTrue);
    expect(r.contains(DateTime(2026, 3, 31)), isFalse);
  });

  testWidgets('range picker takes two days in either order', (t) async {
    await pumpSu(
      t,
      Host<SuDateRange?>(
        initial: SuDateRange(DateTime(2026, 12, 1), DateTime(2026, 12, 2)),
        builder: (v, set) => SuDateRangePicker(
          label: 'Stay',
          value: v,
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          onChanged: set,
        ),
      ),
    );
    await t.tap(find.textContaining('1 December 2026 to'));
    await t.pumpAndSettle();
    await t.tap(find.text('20'));
    await t.pump();
    expect(find.text('Choose the last day'), findsOneWidget);
    await t.tap(find.text('10'));
    await t.pumpAndSettle();
    expect(find.text('10 December 2026 to 20 December 2026'), findsOneWidget);
    expect(find.byType(SuCalendar), findsNothing);
  });

  test('file sizes and checks', () {
    expect(suFormatBytes(512), '512 B');
    expect(suFormatBytes(1536), '1.5 KB');
    expect(suFormatBytes(20 * 1024 * 1024), '20 MB');
    const pdf = {'pdf'};
    expect(suCheckFile('a.PDF', 10, extensions: pdf, maxBytes: 10), isNull);
    expect(suCheckFile('a.exe', 1, extensions: pdf), contains('pdf'));
    expect(suCheckFile('pdf', 1, extensions: pdf), isNotNull);
    expect(suCheckFile('a.pdf', 11, maxBytes: 10), 'Larger than 10 B');
  });

  testWidgets('upload list reports browse, retry and remove', (t) async {
    final seen = <String>[];
    await pumpSu(
      t,
      SuFileUpload(
        label: 'Files',
        dragging: true,
        onBrowse: () => seen.add('browse'),
        onRetry: (f) => seen.add('retry ${f.id}'),
        onRemove: (f) => seen.add('remove ${f.id}'),
        files: const [
          SuUploadFile(id: 'a', name: 'a.txt', bytes: 1, progress: 0.5),
          SuUploadFile(id: 'b', name: 'b.txt', bytes: 1, error: 'Failed'),
        ],
      ),
    );
    expect(find.text('Release to add'), findsOneWidget);
    expect(find.text('1 B · 50%'), findsOneWidget);
    expect(find.byType(SuProgressBar), findsOneWidget);
    await t.tap(find.text('Choose files'));
    await t.tap(find.bySemanticsLabel('Retry b.txt'));
    await t.tap(find.bySemanticsLabel('Remove a.txt'));
    expect(seen, ['browse', 'retry b', 'remove a']);
    expect(find.bySemanticsLabel('Retry a.txt'), findsNothing);
  });

  testWidgets('tree table opens, sorts siblings and takes arrows', (t) async {
    final picked = <_Row>[];
    await pumpSu(
      t,
      SuTreeTable<_Row>(
        onSelected: picked.add,
        columns: [
          SuColumn(title: 'Name', text: (r) => r.$1),
          SuColumn(title: 'Size', text: (r) => '${r.$2}', sortBy: (r) => r.$2),
        ],
        rows: const [
          SuTreeRow(
            ('big', 9),
            children: [SuTreeRow(('kid-b', 2)), SuTreeRow(('kid-a', 1))],
          ),
          SuTreeRow(('small', 3)),
        ],
      ),
    );
    double y(String s) => t.getTopLeft(find.text(s)).dy;
    expect(find.text('kid-a'), findsNothing);
    await t.tap(find.text('big'));
    await t.pump();
    expect(picked, [('big', 9)]);
    await t.tap(find.text('Size'));
    await t.pump();
    expect(y('small'), lessThan(y('big')));
    expect(y('big'), lessThan(y('kid-a')), reason: 'children stay below');
    expect(y('kid-a'), lessThan(y('kid-b')));
    // Focus reaches the header first, then the two rows above "big".
    for (var i = 0; i < 3; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
    }
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pump();
    expect(find.text('kid-a'), findsNothing);
  });
}
