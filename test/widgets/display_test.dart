import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

Widget _app(Widget child, {Brightness b = Brightness.light}) => SuApp(
  brightness: b,
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 500, child: child),
  ),
);

void main() {
  group('SuNotification', () {
    for (final s in SuStatus.values) {
      testWidgets('renders ${s.name} with title and message', (t) async {
        await t.pumpWidget(
          _app(
            SuNotification(status: s, title: 'Heads up', message: 'Details'),
          ),
        );
        expect(find.text('Heads up'), findsOneWidget);
        expect(find.text('Details'), findsOneWidget);
      });
    }

    testWidgets('action and close callbacks fire', (t) async {
      var action = 0, close = 0;
      await t.pumpWidget(
        _app(
          SuNotification(
            status: SuStatus.warning,
            title: 'T',
            actionLabel: 'Fix',
            onAction: () => action++,
            onClose: () => close++,
          ),
        ),
      );
      await t.tap(find.text('Fix'));
      await t.tap(find.byKey(const Key('su-notification-close')));
      expect((action, close), (1, 1));
    });
  });

  group('SuProgressBar', () {
    testWidgets('fills the given fraction of its width', (t) async {
      await t.pumpWidget(_app(const SuProgressBar(value: 0.25)));
      final fill = t.getSize(find.byKey(const Key('su-progress-fill'))).width;
      final track = t.getSize(find.byKey(const Key('su-progress-track'))).width;
      expect(fill / track, closeTo(0.25, 0.001));
    });

    testWidgets('clamps out-of-range values', (t) async {
      await t.pumpWidget(_app(const SuProgressBar(value: 3)));
      final fill = t.getSize(find.byKey(const Key('su-progress-fill'))).width;
      final track = t.getSize(find.byKey(const Key('su-progress-track'))).width;
      expect(fill, track);
    });

    testWidgets('indeterminate animates without errors', (t) async {
      await t.pumpWidget(_app(const SuProgressBar()));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('su-progress-track')), findsOneWidget);
    });
  });

  testWidgets('SuSpinner animates and can be removed cleanly', (t) async {
    await t.pumpWidget(_app(const SuSpinner()));
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpWidget(_app(const SizedBox()));
  });

  group('SuTag and SuBadge', () {
    testWidgets('tag renders neutral and status variants', (t) async {
      await t.pumpWidget(
        _app(
          const Wrap(
            children: [
              SuTag(label: 'Plain'),
              SuTag(label: 'Ok', status: SuStatus.success),
              SuTag(label: 'Bad', status: SuStatus.error),
            ],
          ),
        ),
      );
      expect(find.text('Plain'), findsOneWidget);
      expect(find.text('Bad'), findsOneWidget);
    });

    testWidgets('badge shows count, caps at 99+, hides zero', (t) async {
      await t.pumpWidget(
        _app(const SuBadge(count: 7, child: SizedBox(width: 20, height: 20))),
      );
      expect(find.text('7'), findsOneWidget);
      await t.pumpWidget(
        _app(const SuBadge(count: 250, child: SizedBox(width: 20, height: 20))),
      );
      expect(find.text('99+'), findsOneWidget);
      await t.pumpWidget(
        _app(const SuBadge(count: 0, child: SizedBox(width: 20, height: 20))),
      );
      expect(find.byKey(const Key('su-badge')), findsNothing);
    });
  });

  group('SuTabs', () {
    testWidgets('reports taps and marks the selected tab', (t) async {
      int? got;
      await t.pumpWidget(
        _app(
          SuTabs(
            tabs: const ['One', 'Two', 'Three'],
            index: 0,
            onChanged: (i) => got = i,
          ),
        ),
      );
      expect(find.byKey(const Key('su-tab-indicator')), findsOneWidget);
      await t.tap(find.text('Three'));
      expect(got, 2);
    });
  });

  group('SuListTile', () {
    testWidgets('shows title, subtitle, leading and trailing; taps', (t) async {
      var n = 0;
      await t.pumpWidget(
        _app(
          SuListTile(
            title: 'Item',
            subtitle: 'Sub',
            leading: const Text('L'),
            trailing: const Text('R'),
            onTap: () => n++,
          ),
        ),
      );
      for (final s in ['Item', 'Sub', 'L', 'R']) {
        expect(find.text(s), findsOneWidget);
      }
      await t.tap(find.text('Item'));
      expect(n, 1);
    });

    testWidgets('selected tiles show a selection bar', (t) async {
      await t.pumpWidget(_app(const SuListTile(title: 'A', selected: true)));
      expect(find.byKey(const Key('su-tile-indicator')), findsOneWidget);
      await t.pumpWidget(_app(const SuListTile(title: 'A')));
      expect(find.byKey(const Key('su-tile-indicator')), findsNothing);
    });
  });

  testWidgets('SuDivider is 1px in either direction', (t) async {
    await t.pumpWidget(
      _app(
        const Column(
          children: [
            SuDivider(),
            SizedBox(
              height: 30,
              child: Row(children: [SuDivider(vertical: true)]),
            ),
          ],
        ),
      ),
    );
    final all = t.widgetList<SuDivider>(find.byType(SuDivider)).toList();
    expect(t.getSize(find.byWidget(all[0])).height, 1);
    expect(t.getSize(find.byWidget(all[1])).width, 1);
  });

  testWidgets('SuAvatar shows initials from a name', (t) async {
    await t.pumpWidget(
      _app(
        const Column(
          children: [
            SuAvatar(name: 'Maria Jones'),
            SuAvatar(name: 'madonna'),
            SuAvatar(name: ''),
          ],
        ),
      ),
    );
    expect(find.text('MJ'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
    expect(find.text('?'), findsOneWidget);
  });

  group('SuAccordion', () {
    testWidgets('expands and collapses', (t) async {
      await t.pumpWidget(
        _app(const SuAccordion(title: 'More', child: Text('Body'))),
      );
      expect(find.text('Body'), findsNothing);
      await t.tap(find.text('More'));
      await t.pump();
      expect(find.text('Body'), findsOneWidget);
      await t.tap(find.text('More'));
      await t.pump();
      expect(find.text('Body'), findsNothing);
    });

    testWidgets('can start expanded', (t) async {
      await t.pumpWidget(
        _app(
          const SuAccordion(
            title: 'More',
            initiallyExpanded: true,
            child: Text('Body'),
          ),
        ),
      );
      expect(find.text('Body'), findsOneWidget);
    });
  });

  testWidgets('SuDataTable renders headers and cells', (t) async {
    await t.pumpWidget(
      _app(
        const SuDataTable(
          columns: ['Name', 'Role'],
          rows: [
            ['Ann', 'Admin'],
            ['Bob', 'User'],
          ],
        ),
      ),
    );
    for (final s in ['Name', 'Role', 'Ann', 'Admin', 'Bob', 'User']) {
      expect(find.text(s), findsOneWidget);
    }
  });

  group('dialogs and toasts', () {
    Future<BuildContext> host(WidgetTester t) async {
      late BuildContext ctx;
      await t.pumpWidget(
        SuApp(
          brightness: Brightness.light,
          home: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      return ctx;
    }

    testWidgets('showSuDialog returns the value of the pressed action', (
      t,
    ) async {
      final ctx = await host(t);
      final future = showSuDialog<String>(
        ctx,
        builder: (c) => SuDialog(
          title: 'Delete?',
          actions: [
            SuButton(
              label: 'Cancel',
              kind: SuButtonKind.secondary,
              onPressed: () => Navigator.of(c).pop('cancel'),
            ),
            SuButton(
              label: 'Delete',
              onPressed: () => Navigator.of(c).pop('delete'),
            ),
          ],
          child: const Text('This cannot be undone.'),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Delete?'), findsOneWidget);
      expect(find.text('This cannot be undone.'), findsOneWidget);
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(await future, 'delete');
      expect(find.text('Delete?'), findsNothing);
    });

    testWidgets('Escape and tapping the scrim dismiss with null', (t) async {
      final ctx = await host(t);
      var f = showSuDialog<String>(
        ctx,
        builder: (_) => const SuDialog(title: 'A', child: Text('x')),
      );
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(await f, isNull);

      f = showSuDialog<String>(
        ctx,
        builder: (_) => const SuDialog(title: 'B', child: Text('x')),
      );
      await t.pumpAndSettle();
      await t.tapAt(const Offset(5, 5));
      await t.pumpAndSettle();
      expect(await f, isNull);
      expect(find.text('B'), findsNothing);
    });

    testWidgets('a toast appears, then disappears on its own', (t) async {
      final ctx = await host(t);
      showSuToast(
        ctx,
        'Saved',
        status: SuStatus.success,
        duration: const Duration(seconds: 2),
      );
      await t.pump();
      expect(find.text('Saved'), findsOneWidget);
      await t.pump(const Duration(seconds: 3));
      await t.pump();
      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('a toast can be dismissed with its close button', (t) async {
      final ctx = await host(t);
      showSuToast(ctx, 'Saved', duration: const Duration(seconds: 30));
      await t.pump();
      await t.tap(find.byKey(const Key('su-notification-close')));
      await t.pump();
      expect(find.text('Saved'), findsNothing);
      await t.pump(const Duration(seconds: 31)); // timer is a no-op afterwards
    });
  });

  testWidgets('SuTooltip shows its message on hover and hides on exit', (
    t,
  ) async {
    await t.pumpWidget(
      _app(
        const Padding(
          padding: EdgeInsets.all(100),
          child: SuTooltip(
            message: 'Helpful',
            child: SizedBox(width: 40, height: 40),
          ),
        ),
      ),
    );
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    expect(find.text('Helpful'), findsNothing);
    await mouse.moveTo(t.getCenter(find.byType(SuTooltip)));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Helpful'), findsOneWidget);
    await mouse.moveTo(const Offset(700, 500));
    await t.pump();
    expect(find.text('Helpful'), findsNothing);
  });

  group('SuAccentPicker', () {
    Widget picker(SuAccentChoice sel, ValueChanged<SuAccentChoice> f) =>
        _app(SuAccentPicker(selected: sel, onChanged: f));

    testWidgets('shows every preset and marks the selected one', (t) async {
      await t.pumpWidget(picker(SuAccentChoice.preset(SuAccents.teal), (_) {}));
      for (final p in SuAccents.all) {
        expect(find.byKey(Key('accent-${p.id}')), findsOneWidget);
      }
      expect(find.byKey(const Key('accent-custom')), findsOneWidget);
      expect(find.byKey(const Key('accent-selected')), findsOneWidget);
    });

    testWidgets('tapping a preset reports it', (t) async {
      SuAccentChoice? got;
      await t.pumpWidget(
        picker(SuAccentChoice.preset(SuAccents.cobalt), (c) => got = c),
      );
      await t.tap(find.byKey(const Key('accent-orange')));
      expect(got?.id, 'orange');
      expect(got?.seed, SuAccents.orange.seed);
    });

    testWidgets('custom: hex input applies a valid colour', (t) async {
      SuAccentChoice? got;
      await t.pumpWidget(
        picker(SuAccentChoice.preset(SuAccents.cobalt), (c) => got = c),
      );
      await t.tap(find.byKey(const Key('accent-custom')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('accent-hex')), '#FF00AA');
      await t.pump();
      await t.tap(find.byKey(const Key('accent-apply')));
      await t.pumpAndSettle();
      expect(got?.id, 'custom');
      expect(got?.seed, const Color(0xFFFF00AA));
    });

    testWidgets('custom: an invalid hex shows an error and blocks Apply', (
      t,
    ) async {
      SuAccentChoice? got;
      await t.pumpWidget(
        picker(SuAccentChoice.preset(SuAccents.cobalt), (c) => got = c),
      );
      await t.tap(find.byKey(const Key('accent-custom')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('accent-hex')), 'nope');
      await t.pump();
      expect(find.text('Enter a hex colour such as #0F62FE'), findsOneWidget);
      await t.tap(find.byKey(const Key('accent-apply')));
      await t.pumpAndSettle();
      expect(got, isNull);
    });

    testWidgets('custom: cancel changes nothing', (t) async {
      SuAccentChoice? got;
      await t.pumpWidget(
        picker(SuAccentChoice.preset(SuAccents.cobalt), (c) => got = c),
      );
      await t.tap(find.byKey(const Key('accent-custom')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('accent-cancel')));
      await t.pumpAndSettle();
      expect(got, isNull);
    });
  });
}
