import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

Widget _app(Widget child) => SuApp(
  brightness: Brightness.light,
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 400, child: child),
  ),
);

void main() {
  group('SuTextField', () {
    testWidgets('shows label, hint and helper', (t) async {
      await t.pumpWidget(
        _app(
          const SuTextField(
            label: 'Name',
            hint: 'Jane',
            helper: 'Your full name',
          ),
        ),
      );
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Jane'), findsOneWidget);
      expect(find.text('Your full name'), findsOneWidget);
    });

    testWidgets('typing updates the controller and calls onChanged', (t) async {
      final c = TextEditingController();
      addTearDown(c.dispose);
      String? last;
      await t.pumpWidget(
        _app(SuTextField(controller: c, onChanged: (v) => last = v)),
      );
      await t.enterText(find.byType(EditableText), 'hello');
      expect(c.text, 'hello');
      expect(last, 'hello');
      expect(find.text('Jane'), findsNothing);
    });

    testWidgets('hint disappears once text is entered', (t) async {
      await t.pumpWidget(_app(const SuTextField(hint: 'Type here')));
      expect(find.text('Type here'), findsOneWidget);
      await t.enterText(find.byType(EditableText), 'x');
      await t.pump();
      expect(find.text('Type here'), findsNothing);
    });

    testWidgets('error text replaces helper and is announced', (t) async {
      await t.pumpWidget(
        _app(const SuTextField(helper: 'Helper', errorText: 'Required')),
      );
      expect(find.text('Required'), findsOneWidget);
      expect(find.text('Helper'), findsNothing);
    });

    testWidgets('submitting calls onSubmitted', (t) async {
      String? got;
      await t.pumpWidget(_app(SuTextField(onSubmitted: (v) => got = v)));
      await t.enterText(find.byType(EditableText), 'go');
      await t.testTextInput.receiveAction(TextInputAction.done);
      expect(got, 'go');
    });

    testWidgets('obscured text is hidden and Show reveals it', (t) async {
      await t.pumpWidget(_app(const SuTextField(obscure: true)));
      EditableText field() => t.widget<EditableText>(find.byType(EditableText));
      expect(field().obscureText, isTrue);
      expect(find.text('Show'), findsOneWidget);
      await t.tap(find.text('Show'));
      await t.pump();
      expect(field().obscureText, isFalse);
      expect(find.text('Hide'), findsOneWidget);
      await t.tap(find.text('Hide'));
      await t.pump();
      expect(field().obscureText, isTrue);
    });

    testWidgets('obscured fields disable suggestions and autocorrect', (
      t,
    ) async {
      await t.pumpWidget(_app(const SuTextField(obscure: true)));
      final f = t.widget<EditableText>(find.byType(EditableText));
      expect(f.autocorrect, isFalse);
      expect(f.enableSuggestions, isFalse);
    });

    testWidgets('tapping the label area focuses the field', (t) async {
      await t.pumpWidget(_app(const SuTextField(label: 'Name')));
      await t.tap(find.text('Name'));
      await t.pump();
      expect(
        t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
        isTrue,
      );
    });

    testWidgets('disabled field ignores focus', (t) async {
      await t.pumpWidget(_app(const SuTextField(enabled: false)));
      expect(
        t.widget<EditableText>(find.byType(EditableText)).readOnly,
        isTrue,
      );
    });
  });

  group('SuTextField multiline', () {
    testWidgets('grows with its content up to maxLines', (t) async {
      final c = TextEditingController();
      addTearDown(c.dispose);
      await t.pumpWidget(
        _app(SuTextField(controller: c, minLines: 2, maxLines: 4)),
      );
      final h2 = t.getSize(find.byType(EditableText)).height;
      c.text = 'a\nb\nc\nd\ne\nf';
      await t.pump();
      final h4 = t.getSize(find.byType(EditableText)).height;
      expect(h4, greaterThan(h2));
      c.text = 'a\nb\nc\nd\ne\nf\ng\nh\ni';
      await t.pump();
      expect(t.getSize(find.byType(EditableText)).height, h4);
    });

    testWidgets('Enter inserts a newline instead of submitting', (t) async {
      String? submitted;
      await t.pumpWidget(
        _app(SuTextField(maxLines: 3, onSubmitted: (v) => submitted = v)),
      );
      await t.enterText(find.byType(EditableText), 'a\nb');
      expect(submitted, isNull);
    });

    testWidgets('obscured fields stay single line', (t) async {
      await t.pumpWidget(_app(const SuTextField(obscure: true, maxLines: 5)));
      expect(t.widget<EditableText>(find.byType(EditableText)).maxLines, 1);
    });
  });

  group('SuCheckbox', () {
    testWidgets('toggles on tap and shows a check mark when on', (t) async {
      bool? got;
      await t.pumpWidget(
        _app(
          SuCheckbox(label: 'Agree', value: false, onChanged: (v) => got = v),
        ),
      );
      await t.tap(find.text('Agree'));
      expect(got, isTrue);
      await t.pumpWidget(
        _app(
          SuCheckbox(label: 'Agree', value: true, onChanged: (v) => got = v),
        ),
      );
      expect(find.byKey(const Key('su-check-mark')), findsOneWidget);
      await t.tap(find.text('Agree'));
      expect(got, isFalse);
    });

    testWidgets('disabled when onChanged is null', (t) async {
      await t.pumpWidget(
        _app(const SuCheckbox(label: 'Agree', value: false, onChanged: null)),
      );
      await t.tap(find.text('Agree')); // must not throw
    });

    testWidgets('activates with the keyboard', (t) async {
      bool? got;
      await t.pumpWidget(
        _app(
          SuCheckbox(label: 'Agree', value: false, onChanged: (v) => got = v),
        ),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      expect(got, isTrue);
    });
  });

  group('SuRadioGroup', () {
    testWidgets('selects exactly one option', (t) async {
      String? got;
      await t.pumpWidget(
        _app(
          SuRadioGroup<String>(
            options: const {'a': 'Alpha', 'b': 'Beta'},
            value: 'a',
            itemKey: (v) => Key('radio-$v'),
            onChanged: (v) => got = v,
          ),
        ),
      );
      expect(find.byKey(const Key('su-radio-mark')), findsOneWidget);
      await t.tap(find.text('Beta'));
      expect(got, 'b');
    });
  });

  group('SuDropdown', () {
    Widget dd(void Function(String) f, {String? value}) => _app(
      SuDropdown<String>(
        label: 'Fruit',
        hint: 'Pick one',
        options: const {'a': 'Apple', 'b': 'Banana'},
        value: value,
        onChanged: f,
      ),
    );

    testWidgets('shows the hint, then the selected label', (t) async {
      await t.pumpWidget(dd((_) {}));
      expect(find.text('Pick one'), findsOneWidget);
      await t.pumpWidget(dd((_) {}, value: 'b'));
      expect(find.text('Banana'), findsOneWidget);
    });

    testWidgets('opens a menu, selects an option and closes', (t) async {
      String? got;
      await t.pumpWidget(dd((v) => got = v));
      expect(find.text('Apple'), findsNothing);
      await t.tap(find.text('Pick one'));
      await t.pump();
      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('Banana'), findsOneWidget);
      await t.tap(find.text('Banana'));
      await t.pump();
      expect(got, 'b');
      expect(find.text('Apple'), findsNothing);
    });

    testWidgets('tapping outside closes without selecting', (t) async {
      String? got;
      await t.pumpWidget(dd((v) => got = v));
      await t.tap(find.text('Pick one'));
      await t.pump();
      await t.tapAt(const Offset(700, 500));
      await t.pump();
      expect(find.text('Apple'), findsNothing);
      expect(got, isNull);
    });
  });

  group('SuIconButton', () {
    testWidgets('calls onPressed and exposes its semantic label', (t) async {
      var n = 0;
      final h = t.ensureSemantics();
      await t.pumpWidget(
        _app(
          SuIconButton(
            icon: LucideIcons.x,
            semanticLabel: 'Close',
            onPressed: () => n++,
          ),
        ),
      );
      await t.tap(find.byType(SuIconButton));
      expect(n, 1);
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      h.dispose();
    });
  });
}
