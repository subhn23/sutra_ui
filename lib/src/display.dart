import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'inputs.dart';
import 'tokens.dart';

const _clear = Color(0x00000000);

enum SuStatus { info, success, warning, error }

Color suStatusColor(SuColors c, SuStatus s) => switch (s) {
  SuStatus.info => c.accent,
  SuStatus.success => c.positive,
  SuStatus.warning => c.notice,
  SuStatus.error => c.negative,
};

/// Status colour that is safe to use for text on a layer (4.5:1).
Color _statusText(SuColors c, SuStatus s) =>
    s == SuStatus.info ? c.accentText : suStatusColor(c, s);

IconData _statusIcon(SuStatus s) => switch (s) {
  SuStatus.info => LucideIcons.info,
  SuStatus.success => LucideIcons.circleCheck,
  SuStatus.warning => LucideIcons.triangleAlert,
  SuStatus.error => LucideIcons.circleX,
};

// ───────────────────────── Notification ─────────────────────────

/// Inline message with a coloured bar on its leading edge.
class SuNotification extends StatelessWidget {
  const SuNotification({
    super.key,
    required this.title,
    this.message,
    this.status = SuStatus.info,
    this.actionLabel,
    this.onAction,
    this.onClose,
  });

  final String title;
  final String? message;
  final SuStatus status;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Semantics(
      liveRegion: true,
      container: true,
      child: SuTheme.styleOf(context).clip(
        Container(
          decoration: BoxDecoration(
            color: c.layerRaised,
            border: Border(
              left: BorderSide(color: suStatusColor(c, status), width: 4),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(
            SuSpace.s4,
            SuSpace.s3,
            SuSpace.s2,
            SuSpace.s3,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  _statusIcon(status),
                  size: 20,
                  color: _statusText(c, status),
                ),
              ),
              const SizedBox(width: SuSpace.s3),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: SuType.subtle(
                          c,
                        ).copyWith(color: c.text, fontWeight: FontWeight.w600),
                      ),
                      if (message != null) ...[
                        const SizedBox(height: 2),
                        Text(message!, style: SuType.subtle(c)),
                      ],
                      if (actionLabel != null) ...[
                        const SizedBox(height: SuSpace.s2),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onAction,
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: Text(
                              actionLabel!,
                              style: SuType.subtle(c).copyWith(
                                color: c.accentText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (onClose != null)
                SuIconButton(
                  key: const Key('su-notification-close'),
                  icon: LucideIcons.x,
                  semanticLabel: 'Close',
                  onPressed: onClose,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Progress ─────────────────────────

/// Linear progress. A null [value] is indeterminate.
class SuProgressBar extends StatefulWidget {
  const SuProgressBar({super.key, this.value, this.label});

  final double? value;
  final String? label;

  @override
  State<SuProgressBar> createState() => _SuProgressBarState();
}

class _SuProgressBarState extends State<SuProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.value == null) _anim.repeat();
  }

  @override
  void didUpdateWidget(SuProgressBar old) {
    super.didUpdateWidget(old);
    if (widget.value == null && !_anim.isAnimating) _anim.repeat();
    if (widget.value != null && _anim.isAnimating) _anim.stop();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final v = widget.value?.clamp(0.0, 1.0);
    return Semantics(
      label: widget.label ?? 'Progress',
      value: v == null ? null : '${(v * 100).round()}%',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: SuSpace.s2),
              child: Text(widget.label!, style: SuType.caption(c)),
            ),
          LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth;
              return Container(
                key: const Key('su-progress-track'),
                height: 4,
                width: double.infinity,
                color: c.border,
                alignment: Alignment.centerLeft,
                child: v != null
                    ? Container(
                        key: const Key('su-progress-fill'),
                        width: w * v,
                        color: c.accent,
                      )
                    : AnimatedBuilder(
                        animation: _anim,
                        builder: (_, _) {
                          final seg = w * 0.35;
                          final x = (w + seg) * _anim.value - seg;
                          return Transform.translate(
                            offset: Offset(x, 0),
                            child: Container(width: seg, color: c.accent),
                          );
                        },
                      ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Rotating ring for indeterminate waits.
class SuSpinner extends StatefulWidget {
  const SuSpinner({super.key, this.size = 24});
  final double size;

  @override
  State<SuSpinner> createState() => _SuSpinnerState();
}

class _SuSpinnerState extends State<SuSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Semantics(
      label: 'Loading',
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _anim,
          builder: (_, _) => CustomPaint(
            painter: _SpinnerPainter(_anim.value, c.accent, c.border),
          ),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  _SpinnerPainter(this.t, this.color, this.track);
  final double t;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width / 8;
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(r, 0, 6.2832, false, base);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color;
    canvas.drawArc(r, t * 6.2832, 1.6, false, arc);
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) =>
      old.t != t || old.color != color || old.track != track;
}

// ───────────────────────── Tag and badge ─────────────────────────

class SuTag extends StatelessWidget {
  const SuTag({super.key, required this.label, this.status});

  final String label;

  /// Null renders a neutral tag.
  final SuStatus? status;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final color = status == null ? c.border : suStatusColor(c, status!);
    final text = status == null ? c.text : _statusText(c, status!);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: SuSpace.s2, vertical: 2),
      margin: const EdgeInsets.only(right: SuSpace.s2, bottom: SuSpace.s1),
      decoration: SuTheme.styleOf(context)
          .control(c, color: c.layer)
          .copyWith(
            border: Border.all(
              color: color,
              width: SuTheme.styleOf(context).line,
            ),
          ),
      child: Text(label, style: SuType.caption(c).copyWith(color: text)),
    );
  }
}

class SuBadge extends StatelessWidget {
  const SuBadge({
    super.key,
    required this.count,
    this.child,
    this.showZero = false,
  });

  final int count;
  final Widget? child;
  final bool showZero;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final visible = count > 0 || showZero;
    final badge = Container(
      key: const Key('su-badge'),
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: SuSpace.s1),
      alignment: Alignment.center,
      color: c.negative,
      child: Text(
        count > 99 ? '99+' : '$count',
        style: SuType.caption(c).copyWith(
          color: c.background,
          fontWeight: FontWeight.w600,
          fontSize: 11,
          height: 1.2,
        ),
      ),
    );
    if (child == null) return visible ? badge : const SizedBox.shrink();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child!,
        if (visible) Positioned(top: -6, right: -8, child: badge),
      ],
    );
  }
}

// ───────────────────────── Tabs ─────────────────────────

/// Underlined tabs. The selected tab has a 2 px accent underline.
class SuTabs extends StatelessWidget {
  const SuTabs({
    super.key,
    required this.tabs,
    required this.index,
    required this.onChanged,
  });

  final List<String> tabs;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < tabs.length; i++)
              Semantics(
                button: true,
                selected: i == index,
                label: tabs[i],
                excludeSemantics: true,
                onTap: () => onChanged(i),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(
                        SuSpace.s4,
                        SuSpace.s3,
                        SuSpace.s4,
                        0,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            tabs[i],
                            style: SuType.body(c).copyWith(
                              fontSize: 14,
                              height: 1.3,
                              color: i == index ? c.text : c.textSubtle,
                              fontWeight: i == index
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: SuSpace.s3),
                          Container(
                            key: i == index
                                ? const Key('su-tab-indicator')
                                : null,
                            height: 2,
                            width: 0,
                            constraints: const BoxConstraints(minWidth: 0),
                            color: i == index ? c.accent : _clear,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── List tile ─────────────────────────

class SuListTile extends StatefulWidget {
  const SuListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool selected;

  @override
  State<SuListTile> createState() => _SuListTileState();
}

class _SuListTileState extends State<SuListTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final tappable = widget.onTap != null;
    return Semantics(
      button: tappable,
      selected: widget.selected,
      label: widget.title,
      onTap: widget.onTap,
      child: MouseRegion(
        cursor: tappable ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Stack(
            children: [
              Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(
                  horizontal: SuSpace.s4,
                  vertical: SuSpace.s3,
                ),
                decoration: BoxDecoration(
                  color: widget.selected || (_hover && tappable)
                      ? c.layerRaised
                      : _clear,
                  border: Border(bottom: BorderSide(color: c.border)),
                ),
                child: Row(
                  children: [
                    if (widget.leading != null) ...[
                      widget.leading!,
                      const SizedBox(width: SuSpace.s4),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(widget.title, style: SuType.body(c)),
                          if (widget.subtitle != null)
                            Text(widget.subtitle!, style: SuType.subtle(c)),
                        ],
                      ),
                    ),
                    if (widget.trailing != null) ...[
                      const SizedBox(width: SuSpace.s4),
                      widget.trailing!,
                    ],
                  ],
                ),
              ),
              if (widget.selected)
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: 0,
                  child: Container(
                    key: const Key('su-tile-indicator'),
                    width: 3,
                    color: c.accent,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class SuDivider extends StatelessWidget {
  const SuDivider({super.key, this.vertical = false});
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return vertical
        ? Container(width: 1, color: c.border)
        : Container(height: 1, color: c.border);
  }
}

// ───────────────────────── Avatar ─────────────────────────

/// A square identity tile with the person's initials.
class SuAvatar extends StatelessWidget {
  const SuAvatar({super.key, required this.name, this.size = 40});
  final String name;
  final double size;

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    final list = parts.toList();
    final first = list.first[0];
    final second = list.length > 1 ? list[1][0] : '';
    return (first + second).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        color: c.layerRaised,
        child: Text(
          initials(name),
          style: SuType.body(c).copyWith(
            fontSize: size * 0.38,
            fontWeight: FontWeight.w600,
            height: 1,
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Accordion ─────────────────────────

class SuAccordion extends StatefulWidget {
  const SuAccordion({
    super.key,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
  });

  final String title;
  final Widget child;
  final bool initiallyExpanded;

  @override
  State<SuAccordion> createState() => _SuAccordionState();
}

class _SuAccordionState extends State<SuAccordion> {
  late bool _open = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    void toggle() => setState(() => _open = !_open);
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _open,
            label: widget.title,
            excludeSemantics: true,
            onTap: toggle,
            child: FocusableActionDetector(
              mouseCursor: SystemMouseCursors.click,
              actions: {
                ActivateIntent: CallbackAction<ActivateIntent>(
                  onInvoke: (_) {
                    toggle();
                    return null;
                  },
                ),
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: toggle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SuSpace.s4,
                    vertical: SuSpace.s4,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(widget.title, style: SuType.body(c)),
                      ),
                      Icon(
                        _open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                        size: 18,
                        color: c.text,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_open)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SuSpace.s4,
                0,
                SuSpace.s4,
                SuSpace.s4,
              ),
              child: widget.child,
            ),
        ],
      ),
    );
  }
}

// ───────────────────────── Data table ─────────────────────────

class SuDataTable extends StatelessWidget {
  const SuDataTable({super.key, required this.columns, required this.rows});

  final List<String> columns;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    Widget row(List<String> cells, {bool header = false}) => Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: SuSpace.s4),
      decoration: BoxDecoration(
        color: header ? c.layerRaised : _clear,
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: Row(
        children: [
          for (final cell in cells)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: SuSpace.s3),
                child: Text(
                  cell,
                  style: SuType.subtle(c).copyWith(
                    color: header ? c.text : c.text,
                    fontWeight: header ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [row(columns, header: true), for (final r in rows) row(r)],
    );
  }
}
