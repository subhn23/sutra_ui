import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

void main() {
  Future<int?> pickLast(WidgetTester t, Alignment where, {int? value}) async {
    t.view.physicalSize = const Size(400, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    int? picked;
    await t.pumpWidget(
      SuApp(
        title: 't',
        home: Align(
          alignment: where,
          child: SizedBox(
            width: 200,
            child: SuDropdown<int>(
              label: 'Hour',
              options: {for (var i = 0; i < 24; i++) i: 'h$i'},
              value: value,
              onChanged: (v) => picked = v,
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text(value == null ? 'Select' : 'h$value'));
    await t.pumpAndSettle();
    if (value != null) {
      // Opened at the choice already made.
      final shown = t.getRect(find.text('h$value').last);
      expect(shown.top, greaterThanOrEqualTo(0));
      expect(shown.bottom, lessThanOrEqualTo(700));
    }
    // The list never covers the box it opened from.
    final list = t.getRect(find.byType(SingleChildScrollView).last);
    final box = t.getRect(
      find.text(value == null ? 'Select' : 'h$value').first,
    );
    expect(list.overlaps(box), isFalse);
    await t.scrollUntilVisible(
      find.text('h23'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await t.pumpAndSettle();
    final last = t.getRect(find.text('h23'));
    expect(last.top, greaterThanOrEqualTo(0));
    expect(last.bottom, lessThanOrEqualTo(700));
    await t.tap(find.text('h23'));
    await t.pumpAndSettle();
    return picked;
  }

  for (final (name, where) in [
    ('top', Alignment.topCenter),
    ('middle', Alignment.center),
    ('bottom', Alignment.bottomCenter),
  ]) {
    testWidgets('a long list can be used to its end from the $name', (t) async {
      expect(await pickLast(t, where), 23);
    });
  }

  testWidgets('opens at the current choice', (t) async {
    expect(await pickLast(t, Alignment.bottomCenter, value: 18), 23);
  });
}
