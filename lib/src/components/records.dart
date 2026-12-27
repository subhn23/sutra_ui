import 'package:flutter/widgets.dart';

import '../style.dart';
import '../tokens.dart';

/// A page title with a small line above it. A printed design adds its border.
class SuScreenTitle extends StatelessWidget {
  const SuScreenTitle({super.key, required this.title, this.overline});

  final String title;
  final String? overline;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final style = SuTheme.styleOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (style.ornament == SuOrnament.print)
          SizedBox(
            key: const Key('su-print-band'),
            height: 16,
            child: CustomPaint(painter: _BandPainter(c.accent, c.background)),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: SuSpace.s3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (overline != null) Text(overline!, style: SuType.caption(c)),
              Semantics(
                header: true,
                child: Text(title, style: style.heading(SuType.title(c))),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One headline number on the highlight surface.
class SuFigureCard extends StatelessWidget {
  const SuFigureCard({
    super.key,
    required this.label,
    required this.figure,
    this.caption,
  });

  final String label;
  final String figure;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final style = SuTheme.styleOf(context);
    final small = SuType.subtle(c).copyWith(color: c.onSecondary);
    Widget body = Padding(
      padding: const EdgeInsets.all(SuSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: small),
          // A large amount shrinks to fit rather than wrapping mid-number.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              figure,
              style: style.heading(
                SuType.title(c).copyWith(
                  fontSize: style.figureSize,
                  fontWeight: FontWeight.w600,
                  color: c.onSecondary,
                ),
              ),
            ),
          ),
          if (caption != null) Text(caption!, style: small),
        ],
      ),
    );
    if (style.ornament != SuOrnament.none) {
      // A second rule inside the edge, as on a ledger heading or a print.
      body = Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          border: Border.all(color: c.onSecondary.withValues(alpha: 0.5)),
        ),
        child: body,
      );
    }
    return Semantics(
      container: true,
      child: Container(
        width: double.infinity,
        decoration: style.panel(c, color: c.secondary),
        child: body,
      ),
    );
  }
}

/// How urgent a record is. The text says it too; colour only reinforces it.
enum SuRecordTone { normal, warning, overdue }

class SuRecord {
  const SuRecord({
    required this.title,
    required this.detail,
    this.trailing,
    this.tone = SuRecordTone.normal,
    this.onTap,
    this.icon,
  });

  final String title;
  final String detail;
  final String? trailing;
  final SuRecordTone tone;
  final VoidCallback? onTap;

  /// Drawn before the title. Decorative: the text must say what it is.
  final IconData? icon;
}

/// Records drawn as the design lists them: cards, ruled lines or dotted lines.
class SuRecordList extends StatelessWidget {
  const SuRecordList({super.key, required this.records});

  final List<SuRecord> records;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final style = SuTheme.styleOf(context);
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final r in records) _row(c, style, r)],
    );
    if (style.ornament != SuOrnament.ledger) return list;
    return Container(
      key: const Key('su-ledger-margin'),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: c.accent.withValues(alpha: 0.5), width: 2),
        ),
      ),
      child: list,
    );
  }

  Widget _row(SuColors c, SuStyle style, SuRecord r) {
    final detail = switch (r.tone) {
      SuRecordTone.normal => c.textSubtle,
      SuRecordTone.warning => c.notice,
      SuRecordTone.overdue => c.negative,
    };
    Widget row = Padding(
      padding: const EdgeInsets.all(SuSpace.s3),
      child: Row(
        children: [
          if (r.icon case final icon?) ...[
            ExcludeSemantics(child: Icon(icon, size: 24, color: c.accentText)),
            const SizedBox(width: SuSpace.s3),
          ],
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.title,
                  style: SuType.body(c).copyWith(fontWeight: FontWeight.w600),
                ),
                Text(r.detail, style: SuType.subtle(c).copyWith(color: detail)),
              ],
            ),
          ),
          if (r.trailing != null) ...[
            const SizedBox(width: SuSpace.s2),
            Flexible(
              flex: 2,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  r.trailing!,
                  style: SuType.body(c).copyWith(
                    fontSize: style.figureSize > 32 ? 20 : 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
    row = switch (style.rows) {
      SuRowStyle.cards => Container(
        margin: const EdgeInsets.only(bottom: SuSpace.s2),
        decoration: style.panel(c),
        child: row,
      ),
      SuRowStyle.ruled => DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.border)),
        ),
        child: row,
      ),
      SuRowStyle.dotted => CustomPaint(
        foregroundPainter: _DottedPainter(c.borderStrong),
        child: row,
      ),
    };
    return Semantics(
      container: true,
      button: r.onTap != null,
      onTap: r.onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: r.onTap,
        child: row,
      ),
    );
  }
}

class _BandPainter extends CustomPainter {
  const _BandPainter(this.fill, this.dot);

  final Color fill;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = fill);
    final paint = Paint()..color = dot;
    for (var x = 8.0; x < size.width; x += 16) {
      canvas.drawCircle(Offset(x, size.height / 2), 3, paint);
    }
  }

  @override
  bool shouldRepaint(_BandPainter old) => old.fill != fill || old.dot != dot;
}

class _DottedPainter extends CustomPainter {
  const _DottedPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.6);
    for (var x = 2.0; x < size.width; x += 6) {
      canvas.drawCircle(Offset(x, size.height - 1), 1, paint);
    }
  }

  @override
  bool shouldRepaint(_DottedPainter old) => old.color != color;
}
