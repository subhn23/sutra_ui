import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'tokens.dart';

const _clear = Color(0x00000000);

// ───────────────────────── Button ─────────────────────────

/// * primary:   filled accent, the one main action in a view
/// * secondary: filled neutral
/// * tertiary:  outlined, fills on hover
/// * ghost:     text only, for the lowest emphasis
enum SuButtonKind { primary, secondary, tertiary, ghost }

/// Rectangular, 48 px tall. The label sits on the left and the optional icon
/// on the far right edge.
class SuButton extends StatefulWidget {
  const SuButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = SuButtonKind.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final SuButtonKind kind;

  @override
  State<SuButton> createState() => _SuButtonState();
}

class _SuButtonState extends State<SuButton> {
  bool _hover = false;
  bool _focus = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final enabled = widget.onPressed != null;
    final active = enabled && (_hover || _down);
    final s = SuTheme.styleOf(context);

    final (Color bg, Color fg, Color border) = !enabled
        ? switch (widget.kind) {
            SuButtonKind.ghost => (_clear, c.borderStrong, _clear),
            SuButtonKind.tertiary => (_clear, c.borderStrong, c.border),
            _ => (c.border, c.borderStrong, c.border),
          }
        : switch (widget.kind) {
            SuButtonKind.primary => (
              s.primary(c),
              s.onPrimary(c),
              s.primary(c),
            ),
            SuButtonKind.secondary => (c.secondary, c.onSecondary, c.secondary),
            SuButtonKind.tertiary =>
              active
                  ? (c.accent, c.onAccent, c.accent)
                  : (_clear, c.accentText, c.accentText),
            SuButtonKind.ghost => (_clear, c.accentText, _clear),
          };

    var fill = bg;
    if (active) {
      fill = switch (widget.kind) {
        SuButtonKind.primary || SuButtonKind.secondary => Color.alphaBlend(
          c.text.withValues(alpha: _down ? 0.2 : 0.1),
          bg,
        ),
        SuButtonKind.ghost => c.layerRaised,
        SuButtonKind.tertiary => Color.alphaBlend(
          c.text.withValues(alpha: _down ? 0.2 : 0.0),
          bg,
        ),
      };
    }

    final filled =
        widget.kind == SuButtonKind.primary ||
        widget.kind == SuButtonKind.secondary ||
        widget.kind == SuButtonKind.tertiary;
    final label = Text(
      widget.label,
      style: s.controlText(
        SuType.body(c).copyWith(color: fg, fontSize: 14, height: 1.2),
      ),
    );
    // A raised button lifts under the pointer and sinks when pressed.
    final raised = enabled && filled && s.controlShadowOffset > 0;
    final depth = !raised
        ? 0.0
        : (_down ? 0.0 : s.controlShadowOffset + (_hover ? 1 : 0));

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => setState(() => _down = true) : null,
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) => setState(() => _down = false),
          onTap: widget.onPressed,
          child: Container(
            transform: raised
                ? Matrix4.translationValues(
                    s.controlShadowOffset - depth,
                    s.controlShadowOffset - depth,
                    0,
                  )
                : null,
            constraints: const BoxConstraints(minHeight: 48),
            padding: EdgeInsets.only(
              left: SuSpace.s4,
              right: widget.icon != null
                  ? SuSpace.s4
                  : (filled ? SuSpace.s7 : SuSpace.s4),
              top: 15,
              bottom: 15,
            ),
            decoration: BoxDecoration(
              // A shadow is painted behind the whole box, so a raised button
              // needs an opaque fill.
              color: raised && fill == _clear ? c.layer : fill,
              border: Border.all(
                color: filled ? s.frame(c, border) : border,
                width: s.line,
              ),
              borderRadius: s.corners(s.controlRadius),
              boxShadow: raised && depth > 0 ? s.shadow(c, depth) : null,
            ),
            foregroundDecoration: _focus ? s.outline(c.focus) : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(child: label),
                if (widget.icon != null) ...[
                  const SizedBox(width: SuSpace.s7),
                  Icon(widget.icon, size: 18, color: fg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Card (tile) ─────────────────────────

/// A flat rectangular tile: one layer above the page, hairline outline.
class SuCard extends StatelessWidget {
  const SuCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(SuSpace.s5),
  });
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Container(
      padding: padding,
      decoration: SuTheme.styleOf(context).panel(c),
      child: child,
    );
  }
}

// ───────────────────────── Toggle ─────────────────────────

/// A labelled on/off toggle with a square thumb and an explicit On/Off text.
class SuSwitchTile extends StatelessWidget {
  const SuSwitchTile({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final s = SuTheme.styleOf(context);
    return Semantics(
      toggled: value,
      label: label,
      excludeSemantics: true,
      onTap: () => onChanged(!value),
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              onChanged(!value);
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: SuSpace.s3),
            child: Row(
              children: [
                Expanded(child: Text(label, style: SuType.body(c))),
                Text(value ? 'On' : 'Off', style: SuType.caption(c)),
                const SizedBox(width: SuSpace.s3),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 110),
                  width: 48,
                  height: 24,
                  padding: const EdgeInsets.all(4),
                  alignment: value
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: value ? c.accent : c.borderStrong,
                    borderRadius: s.corners(s.controlRadius),
                  ),
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: c.onAccent,
                      borderRadius: s.corners(s.checkRadius),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Slider ─────────────────────────

/// Thin 2 px track with a tall rectangular thumb.
class SuSlider extends StatefulWidget {
  const SuSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
    this.label,
  });

  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String? label;
  final ValueChanged<double> onChanged;

  @override
  State<SuSlider> createState() => _SuSliderState();
}

class _SuSliderState extends State<SuSlider> {
  bool _focus = false;
  final _node = FocusNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  double get _step => widget.divisions == null
      ? (widget.max - widget.min) / 100
      : (widget.max - widget.min) / widget.divisions!;

  void _setFromDx(double dx, double width) {
    final t = (dx / width).clamp(0.0, 1.0);
    var v = widget.min + t * (widget.max - widget.min);
    if (widget.divisions != null) {
      v = widget.min + ((v - widget.min) / _step).round() * _step;
    }
    widget.onChanged(v.clamp(widget.min, widget.max));
  }

  void _nudge(double by) => widget.onChanged(
    (widget.value + by).clamp(widget.min, widget.max).toDouble(),
  );

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final t = ((widget.value - widget.min) / (widget.max - widget.min)).clamp(
      0.0,
      1.0,
    );
    const thumbW = 8.0;
    return Semantics(
      slider: true,
      label: widget.label,
      value: widget.value.round().toString(),
      increasedValue: (widget.value + _step).round().toString(),
      decreasedValue: (widget.value - _step).round().toString(),
      onIncrease: () => _nudge(_step),
      onDecrease: () => _nudge(-_step),
      child: Focus(
        focusNode: _node,
        onFocusChange: (v) => setState(() => _focus = v),
        onKeyEvent: (_, e) {
          if (e is KeyUpEvent) return KeyEventResult.ignored;
          final k = e.logicalKey;
          if (k == LogicalKeyboardKey.arrowRight ||
              k == LogicalKeyboardKey.arrowUp) {
            _nudge(_step);
            return KeyEventResult.handled;
          }
          if (k == LogicalKeyboardKey.arrowLeft ||
              k == LogicalKeyboardKey.arrowDown) {
            _nudge(-_step);
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            return MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) {
                  _node.requestFocus();
                  _setFromDx(d.localPosition.dx, w);
                },
                onHorizontalDragUpdate: (d) =>
                    _setFromDx(d.localPosition.dx, w),
                child: SizedBox(
                  height: 48,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Container(height: 2, color: c.border),
                      Container(height: 2, width: w * t, color: c.accent),
                      Positioned(
                        left: (w - thumbW) * t,
                        child: Container(
                          width: thumbW,
                          height: 24,
                          color: c.accent,
                          foregroundDecoration: _focus
                              ? BoxDecoration(
                                  border: Border.all(color: c.focus, width: 2),
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ───────────────────────── Content switcher ─────────────────────────

/// A boxed set of mutually exclusive options. The selected one is inverted.
class SuSegmented<T> extends StatelessWidget {
  const SuSegmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.itemKey,
  });

  /// Optional key per option, handy for tests.
  final Key Function(T value)? itemKey;
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final s = SuTheme.styleOf(context);
    final entries = options.entries.toList();
    return Align(
      alignment: Alignment.centerLeft,
      widthFactor: 1,
      heightFactor: 1,
      child: Container(
        decoration: s.control(c),
        // Wraps rather than overflows when text is enlarged.
        child: s.clip(
          Wrap(
            children: [
              for (var i = 0; i < entries.length; i++)
                Semantics(
                  key: itemKey?.call(entries[i].key),
                  button: true,
                  selected: entries[i].key == value,
                  label: entries[i].value,
                  excludeSemantics: true,
                  onTap: () => onChanged(entries[i].key),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(entries[i].key),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 110),
                        constraints: const BoxConstraints(minHeight: 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: SuSpace.s5,
                        ),
                        decoration: BoxDecoration(
                          color: entries[i].key == value ? c.text : c.layer,
                          border: i == 0
                              ? null
                              : Border(left: BorderSide(color: c.borderStrong)),
                        ),
                        child: Center(
                          widthFactor: 1,
                          heightFactor: 1,
                          child: Text(
                            entries[i].value,
                            style: SuType.body(c).copyWith(
                              fontSize: 14,
                              height: 1.2,
                              color: entries[i].key == value
                                  ? c.background
                                  : c.textSubtle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Meter ─────────────────────────

/// Flat segmented bar for strength or progress.
class SuMeter extends StatelessWidget {
  const SuMeter({
    super.key,
    required this.segments,
    required this.filled,
    required this.color,
  });
  final int segments;
  final int filled;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final style = SuTheme.styleOf(context);
    return Row(
      children: [
        for (var i = 0; i < segments; i++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              height: 8,
              decoration: BoxDecoration(
                color: i < filled ? color : c.layerRaised,
                borderRadius: style.corners(style.checkRadius),
              ),
            ),
          ),
          if (i < segments - 1) const SizedBox(width: 2),
        ],
      ],
    );
  }
}

// ───────────────────────── Selectable secret text ─────────────────────────

/// Material-free selectable text.
class SuSelectableText extends StatefulWidget {
  const SuSelectableText(this.data, {super.key, this.style});
  final String data;
  final TextStyle? style;

  @override
  State<SuSelectableText> createState() => _SuSelectableTextState();
}

class _SuSelectableTextState extends State<SuSelectableText> {
  final _node = FocusNode(skipTraversal: true);

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SelectableRegion(
    selectionControls: emptyTextSelectionControls,
    focusNode: _node,
    child: Text(widget.data, style: widget.style),
  );
}
