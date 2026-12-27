import 'package:flutter/widgets.dart';

import 'scheme.dart';
import 'style.dart';
import 'tokens.dart';

/// App root without Material: `WidgetsApp` + our theme.
class SuApp extends StatelessWidget {
  const SuApp({
    super.key,
    required this.home,
    this.brightness,
    this.accent,
    this.style = SuStyle.sharp,
    this.title = '',
    this.scheme,
  });

  final Widget home;
  final String title;

  /// Force a brightness; defaults to the platform setting.
  final Brightness? brightness;

  /// The design to draw with.
  final SuStyle style;

  /// Seed for the accent colour. Null keeps the design's own.
  final Color? accent;

  /// A whole colour combination. Takes precedence over [accent].
  final SuScheme? scheme;

  @override
  Widget build(BuildContext context) {
    final b =
        brightness ??
        MediaQuery.maybePlatformBrightnessOf(context) ??
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    final palette = b == Brightness.dark ? style.dark : style.light;
    final colors = scheme != null
        ? scheme!.colors(b, base: palette)
        : accent == null
        ? palette
        : SuColors.forAccent(
            accent!,
            b,
            base: style == SuStyle.sharp ? null : palette,
          );
    return SuTheme(
      colors: colors,
      style: style,
      child: WidgetsApp(
        title: title,
        color: colors.accent,
        debugShowCheckedModeBanner: false,
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (c, _, _) => builder(c),
        ),
        builder: (context, child) => ColoredBox(
          color: colors.background,
          child: DefaultTextStyle(style: SuType.body(colors), child: child!),
        ),
        home: home,
      ),
    );
  }
}
