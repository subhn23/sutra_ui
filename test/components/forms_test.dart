import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('field shows the error instead of the helper', (t) async {
    await pumpSu(
      t,
      const SuField(
        label: 'Name',
        helper: 'Help',
        errorText: 'Bad',
        info: 'Why we ask',
        child: SizedBox(),
      ),
    );
    expect(find.text('Bad'), findsOneWidget);
    expect(find.text('Help'), findsNothing);
    await t.tap(find.bySemanticsLabel('About Name'));
    await t.pumpAndSettle();
    expect(find.text('Why we ask'), findsOneWidget);
  });

  testWidgets('search field clears', (t) async {
    final seen = <String>[];
    await pumpSu(t, SuSearchField(onChanged: seen.add));
    await t.enterText(find.byType(EditableText), 'abc');
    await t.pump();
    await t.tap(find.bySemanticsLabel('Clear search'));
    await t.pump();
    expect(seen, ['abc', '']);
  });

  testWidgets('combo box filters and selects', (t) async {
    String? picked;
    await pumpSu(
      t,
      SuComboBox(
        label: 'Fruit',
        options: const ['Apple', 'Banana'],
        onSelected: (v) => picked = v,
      ),
    );
    await t.enterText(find.byType(EditableText), 'ban');
    await t.pumpAndSettle();
    expect(find.text('Apple'), findsNothing);
    await t.tap(find.text('Banana'));
    expect(picked, 'Banana');
  });

  testWidgets('spin button steps and stops at its limits', (t) async {
    await pumpSu(
      t,
      Host<int>(
        initial: 1,
        builder: (v, set) =>
            SuSpinButton(label: 'Qty', value: v, max: 2, onChanged: set),
      ),
    );
    await t.tap(find.bySemanticsLabel('Increase Qty'));
    await t.pump();
    await t.tap(find.bySemanticsLabel('Increase Qty'));
    await t.pump();
    expect(find.text('2'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pump();
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('chip selects and removes', (t) async {
    var pressed = 0, deleted = 0;
    await pumpSu(
      t,
      SuChip(
        label: 'Work',
        onPressed: () => pressed++,
        onDeleted: () => deleted++,
      ),
    );
    await t.tap(find.text('Work'));
    await t.tap(find.bySemanticsLabel('Remove Work'));
    expect((pressed, deleted), (1, 1));
  });

  testWidgets('tag picker adds and removes', (t) async {
    await pumpSu(
      t,
      Host<Set<String>>(
        initial: const {},
        builder: (v, set) => SuTagPicker(
          label: 'Tags',
          options: const ['Home', 'Work'],
          selected: v,
          onChanged: set,
        ),
      ),
    );
    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    await t.tap(find.text('Work'));
    await t.pumpAndSettle();
    expect(find.byType(SuChip), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Remove Work'));
    await t.pump();
    expect(find.byType(SuChip), findsNothing);
  });

  testWidgets('rating sets a value', (t) async {
    var value = 0;
    await pumpSu(
      t,
      SuRating(label: 'Score', value: 0, onChanged: (v) => value = v),
    );
    await t.tap(find.bySemanticsLabel('4 of 5'));
    expect(value, 4);
  });

  testWidgets('range slider bounds cannot cross', (t) async {
    var range = (20.0, 30.0);
    await pumpSu(
      t,
      SizedBox(
        width: 300,
        child: SuRangeSlider(
          label: 'Age',
          start: 20,
          end: 30,
          min: 0,
          max: 100,
          onChanged: (a, b) => range = (a, b),
        ),
      ),
    );
    final first = find.byType(SuSlider).first;
    await t.tapAt(t.getCenter(first) + const Offset(120, 0));
    expect(range, (30.0, 30.0));
  });

  testWidgets('colour picker reports valid hex only', (t) async {
    final seen = <Color>[];
    await pumpSu(
      t,
      SuColorPicker(color: const Color(0xFF0F62FE), onChanged: seen.add),
    );
    await t.enterText(find.byType(EditableText), '#12');
    await t.pump();
    expect(seen, isEmpty);
    expect(find.textContaining('Enter a hex colour'), findsOneWidget);
    await t.enterText(find.byType(EditableText), '#198038');
    expect(seen, [const Color(0xFF198038)]);
  });

  testWidgets('form validates, saves and resets', (t) async {
    final form = GlobalKey<FormState>();
    String? saved;
    await pumpSu(
      t,
      Form(
        key: form,
        child: SuTextFormField(
          label: 'Name',
          validator: (v) => v!.isEmpty ? 'Required' : null,
          onSaved: (v) => saved = v,
        ),
      ),
    );
    expect(form.currentState!.validate(), isFalse);
    await t.pump();
    expect(find.text('Required'), findsOneWidget);
    await t.enterText(find.byType(EditableText), 'Asha');
    expect(form.currentState!.validate(), isTrue);
    form.currentState!.save();
    expect(saved, 'Asha');
    form.currentState!.reset();
    await t.pump();
    expect(find.text('Asha'), findsNothing);
  });
}
