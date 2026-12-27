import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// How a list of records is laid out.
enum SuRowStyle { cards, ruled, dotted }

/// Decoration that goes beyond shape and colour.
enum SuOrnament { none, ledger, print }

/// A design: the palettes, shape, depth and type that widgets are drawn with.
/// Pick one with `SuApp(style: ...)`. To add a design, declare another constant
/// and list it in [all].
@immutable
class SuStyle {
  const SuStyle({
    required this.id,
    required this.name,
    required this.light,
    required this.dark,
    this.line = 1,
    this.radius = 0,
    this.controlRadius = 0,
    this.checkRadius = 0,
    this.radioRadius = 0,
    this.framed = false,
    this.shadowOffset = 0,
    this.controlShadowOffset = 0,
    this.shadowColorLight = const Color(0x00000000),
    this.shadowColorDark = const Color(0x00000000),
    this.primaryLight,
    this.onPrimaryLight,
    this.primaryDark,
    this.onPrimaryDark,
    this.controlFont,
    this.headingFont,
    this.headingWeight,
    this.rows = SuRowStyle.cards,
    this.ornament = SuOrnament.none,
    this.figureSize = 32,
  });

  final String id;
  final String name;
  final SuColors light;
  final SuColors dark;

  /// Width of outlines.
  final double line;

  /// Corner radius of panels, controls, checkboxes and radios.
  final double radius;
  final double controlRadius;
  final double checkRadius;
  final double radioRadius;

  /// Outline surfaces and controls with [SuColors.borderStrong].
  final bool framed;

  /// Offset of the hard shadow under panels and buttons. Zero means none.
  final double shadowOffset;
  final double controlShadowOffset;
  final Color shadowColorLight;
  final Color shadowColorDark;

  /// Fill of the primary action when it differs from the accent.
  final Color? primaryLight;
  final Color? onPrimaryLight;
  final Color? primaryDark;
  final Color? onPrimaryDark;

  final String? controlFont;
  final String? headingFont;

  /// Set for heading faces that come in one weight only.
  final FontWeight? headingWeight;

  final SuRowStyle rows;
  final SuOrnament ornament;

  /// Size of the headline number of a figure card.
  final double figureSize;

  /// Sharp, flat and bordered. The default.
  static const sharp = SuStyle(
    id: 'sharp',
    name: 'Sharp',
    light: SuColors.light,
    dark: SuColors.dark,
  );

  /// Soft-brutalist: paper surfaces, thick outlines and hard shadows.
  static const retro = SuStyle(
    id: 'retro',
    name: 'Retro',
    light: SuColors.retroLight,
    dark: SuColors.retroDark,
    line: 2,
    radius: 12,
    controlRadius: 8,
    checkRadius: 4,
    radioRadius: 10,
    framed: true,
    shadowOffset: 4,
    controlShadowOffset: 2,
    shadowColorLight: Color(0xFF5C5249),
    shadowColorDark: Color(0xFF12100E),
    primaryLight: Color(0xFFE3C27A),
    onPrimaryLight: Color(0xFF3F3831),
    primaryDark: Color(0xFFB99A55),
    onPrimaryDark: Color(0xFF1F1C18),
    controlFont: SuType.mono,
    headingFont: SuType.mono,
  );

  /// A paper ledger: ruled rows and a margin line.
  static const khata = SuStyle(
    id: 'khata',
    name: 'Khata',
    light: SuColors.khataLight,
    dark: SuColors.khataDark,
    radius: 2,
    controlRadius: 2,
    checkRadius: 2,
    radioRadius: 10,
    rows: SuRowStyle.ruled,
    ornament: SuOrnament.ledger,
    headingFont: SuType.eczar,
  );

  /// A calm courtyard: soft cards and generous corners.
  static const angan = SuStyle(
    id: 'angan',
    name: 'Angan',
    light: SuColors.anganLight,
    dark: SuColors.anganDark,
    radius: 16,
    controlRadius: 14,
    checkRadius: 4,
    radioRadius: 10,
    headingFont: SuType.dmSans,
  );

  /// Block print: a printed border and dotted rules.
  static const chhaap = SuStyle(
    id: 'chhaap',
    name: 'Chhaap',
    light: SuColors.chhaapLight,
    dark: SuColors.chhaapDark,
    line: 1.5,
    radius: 4,
    controlRadius: 4,
    checkRadius: 2,
    radioRadius: 10,
    rows: SuRowStyle.dotted,
    ornament: SuOrnament.print,
    headingFont: SuType.rozhaOne,
    headingWeight: FontWeight.w400,
  );

  /// Big figures on flat blocks.
  static const ank = SuStyle(
    id: 'ank',
    name: 'Ank',
    light: SuColors.ankLight,
    dark: SuColors.ankDark,
    radius: 6,
    controlRadius: 6,
    checkRadius: 2,
    radioRadius: 10,
    rows: SuRowStyle.ruled,
    figureSize: 52,
    headingFont: SuType.spaceGrotesk,
  );

  static const all = [sharp, retro, khata, angan, chhaap, ank];

  /// The primary fill for [c]. A custom accent replaces the design's own.
  Color primary(SuColors c) =>
      (c == light ? primaryLight : (c == dark ? primaryDark : null)) ??
      c.accent;

  Color onPrimary(SuColors c) =>
      (c == light ? onPrimaryLight : (c == dark ? onPrimaryDark : null)) ??
      c.onAccent;

  /// Outline colour: [fallback] unless this design frames everything.
  Color frame(SuColors c, Color fallback) => framed ? c.borderStrong : fallback;

  BorderRadius? corners(double r) => r == 0 ? null : BorderRadius.circular(r);

  /// A hard shadow of [offset], or null when this design has none. The colour
  /// follows the palette in use.
  List<BoxShadow>? shadow(SuColors c, double offset) => offset == 0
      ? null
      : [
          BoxShadow(
            color: c.background.computeLuminance() > 0.2
                ? shadowColorLight
                : shadowColorDark,
            offset: Offset(offset, offset),
          ),
        ];

  /// A panel: card, dialog or menu.
  BoxDecoration panel(
    SuColors c, {
    Color? color,
    Color? border,
    bool raised = true,
  }) => BoxDecoration(
    color: color ?? c.layer,
    border: Border.all(color: frame(c, border ?? c.border), width: line),
    borderRadius: corners(radius),
    boxShadow: raised ? shadow(c, shadowOffset) : null,
  );

  /// A grouped or small control: segmented, chip, tag.
  BoxDecoration control(SuColors c, {Color? color, Color? border}) =>
      BoxDecoration(
        color: color,
        border: Border.all(
          color: frame(c, border ?? c.borderStrong),
          width: line,
        ),
        borderRadius: corners(controlRadius),
      );

  /// A text field or a trigger that looks like one.
  BoxDecoration field(SuColors c, Color color) => framed
      ? control(c, color: color)
      : BoxDecoration(
          color: color,
          border: Border(bottom: BorderSide(color: c.borderStrong)),
        );

  /// Focus or error outline, following the corners of what it surrounds.
  BoxDecoration outline(Color color, [double? r]) => BoxDecoration(
    border: Border.all(color: color, width: 2),
    borderRadius: corners(r ?? controlRadius),
  );

  /// Clips fills to rounded corners. A square design adds no widget.
  Widget clip(Widget child, [double? r]) {
    final shape = corners(r ?? controlRadius);
    return shape == null ? child : ClipRRect(borderRadius: shape, child: child);
  }

  TextStyle heading(TextStyle s) => headingFont == null
      ? s
      : s.copyWith(fontFamily: headingFont, fontWeight: headingWeight);

  TextStyle controlText(TextStyle s) =>
      controlFont == null ? s : s.copyWith(fontFamily: controlFont);
}
