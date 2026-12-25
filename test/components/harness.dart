import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sutra_ui/sutra_ui.dart';

/// Pumps [child] inside the app root, in a window of [size].
Future<void> pumpSu(
  WidgetTester t,
  Widget child, {
  Size size = const Size(800, 900),
  Brightness brightness = Brightness.light,
  double textScale = 1,
  SuStyle style = SuStyle.sharp,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  await t.pumpWidget(
    SuApp(
      brightness: brightness,
      style: style,
      home: Align(alignment: Alignment.topLeft, child: child),
    ),
  );
}

/// Rebuilds [builder] with state, for controlled components.
class Host<T> extends StatefulWidget {
  const Host({super.key, required this.initial, required this.builder});

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<Host<T>> createState() => _HostState<T>();
}

class _HostState<T> extends State<Host<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (v) => setState(() => _value = v));
}
