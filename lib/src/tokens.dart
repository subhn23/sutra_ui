import 'package:flutter/widgets.dart';

import 'accent.dart';
import 'style.dart';

/// Sutra UI is sharp, flat and bordered: rectangles only, hierarchy through
/// tonal layers and hairlines, never shadows or rounded corners. The structure
/// follows IBM Carbon's principles; type is IBM Plex (SIL OFL).
@immutable
class SuColors {
  const SuColors({
    required this.background,
    required this.layer,
    required this.layerRaised,
    required this.border,
    required this.borderStrong,
    required this.text,
    required this.textSubtle,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.focus,
    required this.secondary,
    required this.onSecondary,
    required this.positive,
    required this.notice,
    required this.negative,
  });

  /// Page background.
  final Color background;

  /// Surface of tiles and panels, one step above [background].
  final Color layer;

  /// Hover, selected and pressed surface.
  final Color layerRaised;

  /// Hairline dividers and tile outlines.
  final Color border;

  /// Borders of controls (inputs, toggle tracks): meets 3:1 against [layer].
  final Color borderStrong;

  final Color text;
  final Color textSubtle;

  /// Fill of primary actions and graphical accents.
  final Color accent;
  final Color onAccent;

  /// Accent used for text and icons on surfaces (meets 4.5:1).
  final Color accentText;

  /// Keyboard focus outline.
  final Color focus;

  /// Fill of secondary actions.
  final Color secondary;
  final Color onSecondary;

  final Color positive;
  final Color notice;
  final Color negative;

  /// Colours for any accent [seed]. Contrast-safe in both themes.
  ///
  /// [base] is the palette the accent is applied to; it defaults to the sharp
  /// one for [brightness].
  factory SuColors.forAccent(
    Color seed,
    Brightness brightness, {
    SuColors? base,
  }) =>
      // The default accent keeps its hand-tuned values.
      base == null && seed == const Color(0xFF0F62FE)
      ? (brightness == Brightness.dark ? dark : light)
      : resolveAccent(seed, brightness, base: base);

  SuColors copyWithAccent({
    required Color accent,
    required Color onAccent,
    required Color accentText,
    required Color focus,
  }) => SuColors(
    background: background,
    layer: layer,
    layerRaised: layerRaised,
    border: border,
    borderStrong: borderStrong,
    text: text,
    textSubtle: textSubtle,
    accent: accent,
    onAccent: onAccent,
    accentText: accentText,
    focus: focus,
    secondary: secondary,
    onSecondary: onSecondary,
    positive: positive,
    notice: notice,
    negative: negative,
  );

  List<Color> get _all => [
    background,
    layer,
    layerRaised,
    border,
    borderStrong,
    text,
    textSubtle,
    accent,
    onAccent,
    accentText,
    focus,
    secondary,
    onSecondary,
    positive,
    notice,
    negative,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SuColors && _listEquals(_all, other._all));

  @override
  int get hashCode => Object.hashAll(_all);

  static bool _listEquals(List<Color> a, List<Color> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static const light = SuColors(
    background: Color(0xFFF4F4F4),
    layer: Color(0xFFFFFFFF),
    layerRaised: Color(0xFFE8E8E8),
    border: Color(0xFFC6C6C6),
    borderStrong: Color(0xFF8D8D8D),
    text: Color(0xFF161616),
    textSubtle: Color(0xFF525252),
    accent: Color(0xFF0F62FE),
    onAccent: Color(0xFFFFFFFF),
    accentText: Color(0xFF0043CE),
    focus: Color(0xFF0F62FE),
    secondary: Color(0xFF393939),
    onSecondary: Color(0xFFFFFFFF),
    positive: Color(0xFF198038),
    notice: Color(0xFF8E6A00),
    negative: Color(0xFFDA1E28),
  );

  static const dark = SuColors(
    background: Color(0xFF161616),
    layer: Color(0xFF262626),
    layerRaised: Color(0xFF393939),
    border: Color(0xFF525252),
    borderStrong: Color(0xFF8D8D8D),
    text: Color(0xFFF4F4F4),
    textSubtle: Color(0xFFC6C6C6),
    accent: Color(0xFF0F62FE),
    onAccent: Color(0xFFFFFFFF),
    accentText: Color(0xFF78A9FF),
    focus: Color(0xFFFFFFFF),
    secondary: Color(0xFF6F6F6F),
    onSecondary: Color(0xFFFFFFFF),
    positive: Color(0xFF42BE65),
    notice: Color(0xFFF1C21B),
    negative: Color(0xFFFF8389),
  );

  // The retro design.
  static const retroLight = SuColors(
    background: Color(0xFFEFE7D6),
    layer: Color(0xFFF8F2E5),
    layerRaised: Color(0xFFE8DFCB),
    border: Color(0xFFC9BDA3),
    borderStrong: Color(0xFF5C5249),
    text: Color(0xFF4A4239),
    textSubtle: Color(0xFF635A4F),
    accent: Color(0xFF7A5A14),
    onAccent: Color(0xFFF8F2E5),
    accentText: Color(0xFF6B4E0F),
    focus: Color(0xFF5C5249),
    secondary: Color(0xFFE8DFCB),
    onSecondary: Color(0xFF4A4239),
    positive: Color(0xFF3F6B4D),
    notice: Color(0xFF7A5A14),
    negative: Color(0xFF9C4438),
  );

  static const retroDark = SuColors(
    background: Color(0xFF25221E),
    layer: Color(0xFF2F2B26),
    layerRaised: Color(0xFF3A352F),
    border: Color(0xFF4A443B),
    borderStrong: Color(0xFF8A8071),
    text: Color(0xFFE0D6C4),
    textSubtle: Color(0xFFB9AF9F),
    accent: Color(0xFFC9A95F),
    onAccent: Color(0xFF1F1C18),
    accentText: Color(0xFFD9BC76),
    focus: Color(0xFFE0D6C4),
    secondary: Color(0xFF3A352F),
    onSecondary: Color(0xFFE0D6C4),
    positive: Color(0xFF8FC09B),
    notice: Color(0xFFD9B066),
    negative: Color(0xFFE59585),
  );
}

/// Type scale. Fonts ship inside this package (IBM Plex Sans and IBM Plex
/// Mono, SIL Open Font License).
abstract final class SuType {
  static const sans = 'packages/sutra_ui/IBMPlexSans';
  static const mono = 'packages/sutra_ui/IBMPlexMono';

  static TextStyle body(SuColors c) => TextStyle(
    fontFamily: sans,
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: c.text,
    decoration: TextDecoration.none,
  );
  static TextStyle caption(SuColors c) => body(c).copyWith(
    fontSize: 12,
    height: 1.33,
    letterSpacing: 0.32,
    color: c.textSubtle,
  );
  static TextStyle subtle(SuColors c) => body(c).copyWith(
    fontSize: 14,
    height: 1.43,
    letterSpacing: 0.16,
    color: c.textSubtle,
  );
  static TextStyle heading(SuColors c) =>
      body(c).copyWith(fontSize: 20, height: 1.4, fontWeight: FontWeight.w600);
  static TextStyle title(SuColors c) =>
      body(c).copyWith(fontSize: 28, height: 1.29, fontWeight: FontWeight.w400);
  static TextStyle display(SuColors c) =>
      body(c).copyWith(fontSize: 42, height: 1.19, fontWeight: FontWeight.w300);
  static TextStyle code(SuColors c) =>
      body(c).copyWith(fontFamily: mono, fontSize: 14, height: 1.43);

  /// Large monospaced text for passwords, codes and keys.
  static TextStyle secret(SuColors c) => body(c)
      .copyWith(fontFamily: mono, fontSize: 24, height: 1.35, letterSpacing: 0);
}

/// 4-pt spacing scale. Use these instead of raw numbers.
abstract final class SuSpace {
  static const double s0 = 0;
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 24;
  static const double s6 = 32;
  static const double s7 = 48;
  static const double s8 = 64;
}

/// There is exactly one radius: none.
abstract final class SuRadius {
  static const none = BorderRadius.zero;
}

class SuTheme extends InheritedWidget {
  const SuTheme({
    super.key,
    required this.colors,
    this.style = SuStyle.sharp,
    required super.child,
  });

  final SuColors colors;
  final SuStyle style;

  static SuStyle styleOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SuTheme>()?.style ??
      SuStyle.sharp;

  static SuColors of(BuildContext context) {
    final t = context.dependOnInheritedWidgetOfExactType<SuTheme>();
    assert(t != null, 'No SuTheme found. Wrap the app in SuApp.');
    return t!.colors;
  }

  @override
  bool updateShouldNotify(SuTheme old) =>
      colors != old.colors || style != old.style;
}
