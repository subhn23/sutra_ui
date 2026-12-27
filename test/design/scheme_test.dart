import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

import '../components/harness.dart';

double _ratio(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

void main() {
  const seeds = [
    Color(0xFF000000),
    Color(0xFFFFFFFF),
    Color(0xFFFFFF00),
    Color(0xFF00FF00),
    Color(0xFF0000FF),
    Color(0xFFFF0000),
    Color(0xFF9C3524),
  ];

  for (final b in Brightness.values) {
    test('any seeds give a readable palette, ${b.name}', () {
      for (final style in SuStyle.all) {
        for (final primary in seeds) {
          for (final other in seeds) {
            final c = SuScheme(
              primary: primary,
              highlight: other,
              neutral: other,
            ).colors(b, base: b == Brightness.dark ? style.dark : style.light);
            for (final surface in [c.background, c.layer]) {
              for (final ink in [
                c.text,
                c.textSubtle,
                c.accentText,
                c.positive,
                c.notice,
                c.negative,
              ]) {
                expect(_ratio(ink, surface), greaterThanOrEqualTo(4.5));
              }
              expect(_ratio(c.borderStrong, surface), greaterThanOrEqualTo(3));
            }
            expect(_ratio(c.onAccent, c.accent), greaterThanOrEqualTo(4.5));
            expect(
              _ratio(c.onSecondary, c.secondary),
              greaterThanOrEqualTo(4.5),
            );
          }
        }
      }
    });
  }

  testWidgets('picking a preset reports its scheme', (t) async {
    SuScheme? picked;
    await pumpSu(
      t,
      SingleChildScrollView(
        child: SuSchemePicker(value: null, onChanged: (s) => picked = s),
      ),
    );

    await t.tap(find.byKey(const Key('su-scheme-geru')));

    expect(picked, SuSchemes.all.firstWhere((p) => p.id == 'geru').scheme);
  });

  testWidgets('a print design draws its band and a ledger its margin', (
    t,
  ) async {
    Future<void> show(SuStyle style) => pumpSu(
      t,
      const Column(
        children: [
          SuScreenTitle(title: 'Due'),
          SuRecordList(
            records: [SuRecord(title: 'Rent', detail: 'Friday')],
          ),
        ],
      ),
      style: style,
    );

    await show(SuStyle.chhaap);
    expect(find.byKey(const Key('su-print-band')), findsOneWidget);
    expect(find.byKey(const Key('su-ledger-margin')), findsNothing);

    await show(SuStyle.khata);
    expect(find.byKey(const Key('su-print-band')), findsNothing);
    expect(find.byKey(const Key('su-ledger-margin')), findsOneWidget);
  });
}
