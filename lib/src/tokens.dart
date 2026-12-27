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
    this.font,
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

  /// Text face of the design that owns this palette. Null is IBM Plex Sans.
  final String? font;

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
    font: font,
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
      (other is SuColors &&
          font == other.font &&
          _listEquals(_all, other._all));

  @override
  int get hashCode => Object.hash(font, Object.hashAll(_all));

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
  static const khataLight = SuColors(
    background: Color(0xFFF7F0DC),
    layer: Color(0xFFFBF6E8),
    layerRaised: Color(0xFFEDE4CB),
    border: Color(0xFFB9C4CE),
    borderStrong: Color(0xFF8C2F2F),
    text: Color(0xFF2B2A4C),
    textSubtle: Color(0xFF55503F),
    accent: Color(0xFF8C2F2F),
    onAccent: Color(0xFFFFF8E7),
    accentText: Color(0xFF7A2626),
    focus: Color(0xFF2B2A4C),
    secondary: Color(0xFFEDE4CB),
    onSecondary: Color(0xFF2B2A4C),
    positive: Color(0xFF2F6B3F),
    notice: Color(0xFF7A5000),
    negative: Color(0xFFA81F1F),
    font: SuType.eczar,
  );

  static const khataDark = SuColors(
    background: Color(0xFF1C1B22),
    layer: Color(0xFF24232C),
    layerRaised: Color(0xFF31303B),
    border: Color(0xFF3D4453),
    borderStrong: Color(0xFFB77A73),
    text: Color(0xFFEDE6D2),
    textSubtle: Color(0xFFBDB6A3),
    accent: Color(0xFFE0938A),
    onAccent: Color(0xFF2A0E0C),
    accentText: Color(0xFFEBA79F),
    focus: Color(0xFFEDE6D2),
    secondary: Color(0xFF31303B),
    onSecondary: Color(0xFFEDE6D2),
    positive: Color(0xFF8FCB9B),
    notice: Color(0xFFE3B565),
    negative: Color(0xFFFF9C94),
    font: SuType.eczar,
  );

  static const anganLight = SuColors(
    background: Color(0xFFFAF6F0),
    layer: Color(0xFFFFFFFF),
    layerRaised: Color(0xFFEFEAE0),
    border: Color(0xFFDDD6C8),
    borderStrong: Color(0xFF7D8579),
    text: Color(0xFF27332B),
    textSubtle: Color(0xFF556158),
    accent: Color(0xFFA24A2C),
    onAccent: Color(0xFFFFFFFF),
    accentText: Color(0xFF8F3F24),
    focus: Color(0xFFA24A2C),
    secondary: Color(0xFFE3EADF),
    onSecondary: Color(0xFF27332B),
    positive: Color(0xFF2F6B45),
    notice: Color(0xFF7A5600),
    negative: Color(0xFFA8321F),
    font: SuType.dmSans,
  );

  static const anganDark = SuColors(
    background: Color(0xFF171C19),
    layer: Color(0xFF222823),
    layerRaised: Color(0xFF2D352F),
    border: Color(0xFF3A443D),
    borderStrong: Color(0xFF88968C),
    text: Color(0xFFE8EDE6),
    textSubtle: Color(0xFFBAC4BB),
    accent: Color(0xFFE8957A),
    onAccent: Color(0xFF2C1006),
    accentText: Color(0xFFF0A890),
    focus: Color(0xFFE8EDE6),
    secondary: Color(0xFF2F3D32),
    onSecondary: Color(0xFFE8EDE6),
    positive: Color(0xFF8FCFA0),
    notice: Color(0xFFE0B860),
    negative: Color(0xFFFF9B8A),
    font: SuType.dmSans,
  );

  static const chhaapLight = SuColors(
    background: Color(0xFFF3E9D6),
    layer: Color(0xFFFAF3E4),
    layerRaised: Color(0xFFE9DCC2),
    border: Color(0xFFC9A99A),
    borderStrong: Color(0xFF9C3524),
    text: Color(0xFF1F2340),
    textSubtle: Color(0xFF55483B),
    accent: Color(0xFF9C3524),
    onAccent: Color(0xFFFBEEDC),
    accentText: Color(0xFF8A2C1D),
    focus: Color(0xFF1F3358),
    secondary: Color(0xFF1F3358),
    onSecondary: Color(0xFFF6EAD3),
    positive: Color(0xFF2C6340),
    notice: Color(0xFF754900),
    negative: Color(0xFF9C2A1A),
    font: SuType.mukta,
  );

  static const chhaapDark = SuColors(
    background: Color(0xFF12182A),
    layer: Color(0xFF1A2238),
    layerRaised: Color(0xFF26304A),
    border: Color(0xFF3B4664),
    borderStrong: Color(0xFFC9816F),
    text: Color(0xFFF3E9D6),
    textSubtle: Color(0xFFC6BBA6),
    accent: Color(0xFFE59480),
    onAccent: Color(0xFF2B0D07),
    accentText: Color(0xFFF0A997),
    focus: Color(0xFFF3E9D6),
    secondary: Color(0xFF32476F),
    onSecondary: Color(0xFFF6EAD3),
    positive: Color(0xFF93CDA0),
    notice: Color(0xFFE6B766),
    negative: Color(0xFFFF9F8E),
    font: SuType.mukta,
  );

  static const ankLight = SuColors(
    background: Color(0xFFD5D8CA),
    layer: Color(0xFFE0E2D6),
    layerRaised: Color(0xFFC9CCBD),
    border: Color(0xFF9DA090),
    borderStrong: Color(0xFF55594C),
    text: Color(0xFF1D1F19),
    textSubtle: Color(0xFF3A3D33),
    accent: Color(0xFF1D1F19),
    onAccent: Color(0xFFE8EADF),
    accentText: Color(0xFF1D1F19),
    focus: Color(0xFF1D1F19),
    secondary: Color(0xFFE06B45),
    onSecondary: Color(0xFF1D1F19),
    positive: Color(0xFF1F4D2C),
    notice: Color(0xFF5C3D00),
    negative: Color(0xFF7D1600),
    font: SuType.spaceGrotesk,
  );

  static const ankDark = SuColors(
    background: Color(0xFF1A1C16),
    layer: Color(0xFF24261F),
    layerRaised: Color(0xFF31342A),
    border: Color(0xFF464A3C),
    borderStrong: Color(0xFF8E9380),
    text: Color(0xFFE8EADF),
    textSubtle: Color(0xFFBCC0AF),
    accent: Color(0xFFE8EADF),
    onAccent: Color(0xFF1A1C16),
    accentText: Color(0xFFE8EADF),
    focus: Color(0xFFE8EADF),
    secondary: Color(0xFFE06B45),
    onSecondary: Color(0xFF1D1F19),
    positive: Color(0xFF9BCB8F),
    notice: Color(0xFFE2B95E),
    negative: Color(0xFFFF9C80),
    font: SuType.spaceGrotesk,
  );
}

/// Type scale. Fonts ship inside this package under the SIL Open Font
/// License; see assets/fonts/licenses.
abstract final class SuType {
  static const sans = 'packages/sutra_ui/IBMPlexSans';
  static const mono = 'packages/sutra_ui/IBMPlexMono';
  static const eczar = 'packages/sutra_ui/Eczar';
  static const dmSans = 'packages/sutra_ui/DMSans';
  static const mukta = 'packages/sutra_ui/Mukta';
  static const rozhaOne = 'packages/sutra_ui/RozhaOne';
  static const spaceGrotesk = 'packages/sutra_ui/SpaceGrotesk';

  static TextStyle body(SuColors c) => TextStyle(
    fontFamily: c.font ?? sans,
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
