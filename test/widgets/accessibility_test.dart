import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

Future<void> _pump(WidgetTester t, Widget child, {double scale = 1}) {
  t.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  return t.pumpWidget(
    SuApp(
      home: Center(child: SizedBox(width: 300, child: child)),
    ),
  );
}

Future<void> _meetsTapGuidelines(WidgetTester t) async {
  await expectLater(t, meetsGuideline(androidTapTargetGuideline));
  await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
}

void main() {
  testWidgets('icon button is a 48 px target', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      Center(
        child: SuIconButton(
          icon: const IconData(0x41),
          semanticLabel: 'Edit',
          onPressed: () {},
        ),
      ),
    );
    await _meetsTapGuidelines(t);
    handle.dispose();
  });

  testWidgets('checkbox row is a 48 px target', (t) async {
    final handle = t.ensureSemantics();
    await _pump(t, SuCheckbox(label: 'Pin', value: false, onChanged: (_) {}));
    await _meetsTapGuidelines(t);
    handle.dispose();
  });

  testWidgets('slider is a 48 px target', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      SuSlider(label: 'Length', value: 5, min: 0, max: 10, onChanged: (_) {}),
    );
    await _meetsTapGuidelines(t);
    handle.dispose();
  });

  testWidgets('segments are 48 px targets', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      SuSegmented<int>(
        options: const {0: 'System', 1: 'Light'},
        value: 0,
        onChanged: (_) {},
      ),
    );
    await _meetsTapGuidelines(t);
    handle.dispose();
  });

  testWidgets('segments wrap at 200% text', (t) async {
    await _pump(
      t,
      SuSegmented<int>(
        options: const {0: 'System', 1: 'Light', 2: 'Dark'},
        value: 0,
        onChanged: (_) {},
      ),
      scale: 2,
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('a long button label wraps at 200% text', (t) async {
    await _pump(
      t,
      SuButton(label: 'Import passwords from a browser', onPressed: () {}),
      scale: 2,
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('password field: label and Show are accessible', (t) async {
    final handle = t.ensureSemantics();
    await _pump(t, const SuTextField(label: 'Password', obscure: true));
    await _meetsTapGuidelines(t);
    expect(
      t.getSemantics(find.text('Show')),
      isSemantics(label: 'Show', isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });
}
