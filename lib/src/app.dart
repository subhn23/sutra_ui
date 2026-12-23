import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// App root without Material: `WidgetsApp` + our theme.
class SuApp extends StatelessWidget {
  const SuApp({
    super.key,
    required this.home,
    this.brightness,
    this.accent,
    this.title = '',
  });

  final Widget home;
  final String title;

  /// Force a brightness; defaults to the platform setting.
  final Brightness? brightness;

  /// Seed for the accent colour. Null uses the default cobalt.
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final b =
        brightness ??
        MediaQuery.maybePlatformBrightnessOf(context) ??
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    final colors = accent != null
        ? SuColors.forAccent(accent!, b)
        : (b == Brightness.dark ? SuColors.dark : SuColors.light);
    return SuTheme(
      colors: colors,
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
