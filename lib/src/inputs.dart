import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'style.dart';
import 'tokens.dart';

const _clear = Color(0x00000000);

// ───────────────────────── Text field ─────────────────────────

/// Flat text input: label above, tinted field with a strong bottom border,
/// a 2 px outline on focus or error.
class SuTextField extends StatefulWidget {
  const SuTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.helper,
    this.errorText,
    this.obscure = false,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.trailing,
    this.focusNode,
    this.minLines = 1,
    this.maxLines = 1,
  });

  /// Visible lines at minimum, growing to [maxLines]. Ignored when [obscure].
  final int minLines;
  final int maxLines;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hint;
  final String? helper;
  final String? errorText;

  /// Hides the text and adds a Show/Hide toggle. Also turns off suggestions
  /// and autocorrect.
  final bool obscure;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Widget? trailing;

  @override
  State<SuTextField> createState() => _SuTextFieldState();
}

class _SuTextFieldState extends State<SuTextField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  bool _reveal = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_rebuild);
    _focus.addListener(_rebuild);
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _toggleReveal() => setState(() => _reveal = !_reveal);

  @override
  void dispose() {
    _controller.removeListener(_rebuild);
    _focus.removeListener(_rebuild);
    if (widget.controller == null) _controller.dispose();
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final hasError = widget.errorText != null;
    final showHint = widget.hint != null && _controller.text.isEmpty;
    final outline = hasError
        ? c.negative
        : (_focus.hasFocus ? c.focus : _clear);
    return Semantics(
      label: widget.label,
      textField: true,
      enabled: widget.enabled,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.label != null)
            GestureDetector(
              // The field itself is the target for assistive technology.
              excludeFromSemantics: true,
              onTap: widget.enabled ? _focus.requestFocus : null,
              child: Padding(
                padding: const EdgeInsets.only(bottom: SuSpace.s2),
                // Already the field's semantic label.
                child: ExcludeSemantics(
                  child: Text(widget.label!, style: SuType.caption(c)),
                ),
              ),
            ),
          Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.only(left: SuSpace.s4),
            decoration: SuTheme.styleOf(context)
                .field(c, widget.enabled ? c.layerRaised : c.background),
            foregroundDecoration: SuTheme.styleOf(context).outline(outline),
            child: Row(
              children: [
                Expanded(
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      if (showHint)
                        IgnorePointer(
                          child: Text(
                            widget.hint!,
                            style: SuType.body(c).copyWith(color: c.textSubtle),
                          ),
                        ),
                      EditableText(
                        controller: _controller,
                        focusNode: _focus,
                        style: SuType.body(c),
                        cursorColor: c.text,
                        backgroundCursorColor: c.layerRaised,
                        selectionColor: c.accent.withValues(alpha: 0.3),
                        obscureText: widget.obscure && !_reveal,
                        autocorrect: !widget.obscure,
                        enableSuggestions: !widget.obscure,
                        readOnly: !widget.enabled,
                        autofocus: widget.autofocus,
                        keyboardType: widget.keyboardType,
                        textInputAction:
                            widget.textInputAction ??
                            (widget.maxLines > 1
                                ? TextInputAction.newline
                                : null),
                        onChanged: widget.onChanged,
                        onSubmitted: widget.onSubmitted,
                        minLines: widget.obscure ? 1 : widget.minLines,
                        maxLines: widget.obscure ? 1 : widget.maxLines,
                      ),
                    ],
                  ),
                ),
                if (widget.obscure)
                  Semantics(
                    // Its own node, not merged into the text field.
                    container: true,
                    button: true,
                    label: _reveal ? 'Hide' : 'Show',
                    excludeSemantics: true,
                    onTap: _toggleReveal,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _toggleReveal,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        child: Center(
                          widthFactor: 1,
                          heightFactor: 1,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: SuSpace.s4,
                            ),
                            child: Text(
                              _reveal ? 'Hide' : 'Show',
                              style: SuType.body(c)
                                  .copyWith(fontSize: 14, color: c.accentText),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ?widget.trailing,
              ],
            ),
          ),
          if (hasError || widget.helper != null)
            Padding(
              padding: const EdgeInsets.only(top: SuSpace.s1 + 2),
              child: Text(
                widget.errorText ?? widget.helper!,
                style: SuType.caption(c)
                    .copyWith(color: hasError ? c.negative : c.textSubtle),
              ),
            ),
        ],
      ),
    );
  }
}

// ───────────────────────── Checkbox ─────────────────────────

class SuCheckbox extends StatelessWidget {
  const SuCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;

  /// Null disables the checkbox.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final s = SuTheme.styleOf(context);
    final enabled = onChanged != null;
    void toggle() => onChanged?.call(!value);
    return _Choice(
      enabled: enabled,
      onActivate: toggle,
      semantics: (checked: value, label: label),
      builder: (focused) => Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: value ? c.accent : _clear,
              border: Border.all(
                color: value ? c.accent : c.borderStrong,
                width: 2,
              ),
              borderRadius: s.corners(s.checkRadius),
            ),
            foregroundDecoration: focused
                ? s.outline(c.focus, s.checkRadius)
                : null,
            child: value
                ? Icon(
                    LucideIcons.check,
                    key: const Key('su-check-mark'),
                    size: 16,
                    color: c.onAccent,
                  )
                : null,
          ),
          const SizedBox(width: SuSpace.s3),
          Expanded(
            child: Text(
              label,
              style: SuType.body(c)
                  .copyWith(color: enabled ? c.text : c.borderStrong),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared tap/keyboard/focus handling for checkbox and radio rows.
class _Choice extends StatefulWidget {
  const _Choice({
    required this.enabled,
    required this.onActivate,
    required this.semantics,
    required this.builder,
  });

  final bool enabled;
  final VoidCallback onActivate;
  final ({bool checked, String label}) semantics;
  final Widget Function(bool focused) builder;

  @override
  State<_Choice> createState() => _ChoiceState();
}

class _ChoiceState extends State<_Choice> {
  bool _focus = false;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: widget.semantics.checked,
    label: widget.semantics.label,
    enabled: widget.enabled,
    excludeSemantics: true,
    onTap: widget.enabled ? widget.onActivate : null,
    child: FocusableActionDetector(
      enabled: widget.enabled,
      mouseCursor: widget.enabled
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onShowFocusHighlight: (v) => setState(() => _focus = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onActivate();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? widget.onActivate : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: SuSpace.s2 + 2),
              child: widget.builder(_focus),
            ),
          ),
        ),
      ),
    ),
  );
}

// ───────────────────────── Radio group ─────────────────────────

/// Mutually exclusive options. Square marks, to keep the language free of
/// circles: a selected option shows a solid inner block.
class SuRadioGroup<T> extends StatelessWidget {
  const SuRadioGroup({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
    this.itemKey,
  });

  final Map<T, String> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final String? label;
  final Key Function(T value)? itemKey;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final s = SuTheme.styleOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: SuSpace.s1),
            child: Text(label!, style: SuType.caption(c)),
          ),
        for (final e in options.entries)
          KeyedSubtree(
            key: itemKey?.call(e.key),
            child: _Choice(
              enabled: true,
              onActivate: () => onChanged(e.key),
              semantics: (checked: e.key == value, label: e.value),
              builder: (focused) => Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: e.key == value ? c.accent : c.borderStrong,
                        width: 2,
                      ),
                      borderRadius: s.corners(s.radioRadius),
                    ),
                    foregroundDecoration: focused
                        ? s.outline(c.focus, s.radioRadius)
                        : null,
                    child: e.key == value
                        ? Container(
                            key: const Key('su-radio-mark'),
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: c.accent,
                              borderRadius: s.corners(s.radioRadius),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: SuSpace.s3),
                  Expanded(child: Text(e.value, style: SuType.body(c))),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── Dropdown ─────────────────────────

class SuDropdown<T> extends StatefulWidget {
  const SuDropdown({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
    this.hint = 'Select',
  });

  final Map<T, String> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final String? label;
  final String hint;

  @override
  State<SuDropdown<T>> createState() => _SuDropdownState<T>();
}

class _SuDropdownState<T> extends State<SuDropdown<T>> {
  final _portal = OverlayPortalController();
  final _link = LayerLink();

  /// The box itself: the widget as a whole may be taller, with its label or
  /// in a column that fills its parent.
  final _box = GlobalKey();
  double _width = 0;
  bool _open = false;

  /// Where the list goes, and how tall it may be before it scrolls.
  bool _above = false;
  double _maxHeight = _tallest;

  static const _tallest = 320.0;

  /// Opens downwards while the list fits or there is more room there than
  /// above, keeping clear of the screen's edges and the keyboard.
  void _place() {
    final field = _box.currentContext!.findRenderObject()! as RenderBox;
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final top = field.localToGlobal(Offset.zero, ancestor: overlay).dy;
    final bottom = top + field.size.height;
    final media = MediaQuery.of(context);
    final below =
        overlay.size.height -
        bottom -
        math.max(media.viewPadding.bottom, media.viewInsets.bottom) -
        SuSpace.s2;
    final above = top - media.viewPadding.top - SuSpace.s2;
    _above = below < _tallest && above > below;
    _maxHeight = math.max(48, math.min(_tallest, _above ? above : below));
  }

  void _toggle() {
    if (!_open) _place();
    setState(() => _open = !_open);
    _open ? _portal.show() : _portal.hide();
  }

  void _close() {
    if (!_open) return;
    setState(() => _open = false);
    _portal.hide();
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final s = SuTheme.styleOf(context);
    final selected = widget.value == null ? null : widget.options[widget.value];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: SuSpace.s2),
            child: Text(widget.label!, style: SuType.caption(c)),
          ),
        LayoutBuilder(
          builder: (context, box) {
            _width = box.maxWidth;
            return CompositedTransformTarget(
              link: _link,
              child: OverlayPortal(
                controller: _portal,
                overlayChildBuilder: (_) =>
                    SuTheme(colors: c, style: s, child: _menu(c, s)),
                child: Semantics(
                  button: true,
                  expanded: _open,
                  label: widget.label ?? widget.hint,
                  value: selected,
                  excludeSemantics: true,
                  onTap: _toggle,
                  child: FocusableActionDetector(
                    mouseCursor: SystemMouseCursors.click,
                    actions: {
                      ActivateIntent: CallbackAction<ActivateIntent>(
                        onInvoke: (_) {
                          _toggle();
                          return null;
                        },
                      ),
                    },
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _toggle,
                      child: Container(
                        key: _box,
                        height: 48,
                        padding: const EdgeInsets.symmetric(
                          horizontal: SuSpace.s4,
                        ),
                        decoration: s.field(c, c.layerRaised),
                        foregroundDecoration: _open ? s.outline(c.focus) : null,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                selected ?? widget.hint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SuType.body(c).copyWith(
                                  color: selected == null
                                      ? c.textSubtle
                                      : c.text,
                                ),
                              ),
                            ),
                            Icon(
                              _open
                                  ? LucideIcons.chevronUp
                                  : LucideIcons.chevronDown,
                              size: 18,
                              color: c.text,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _menu(SuColors c, SuStyle s) => Stack(
    children: [
      Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _close,
          child: const SizedBox.expand(),
        ),
      ),
      CompositedTransformFollower(
        link: _link,
        targetAnchor: _above ? Alignment.topLeft : Alignment.bottomLeft,
        followerAnchor: _above ? Alignment.bottomLeft : Alignment.topLeft,
        child: Align(
          alignment: _above ? Alignment.bottomLeft : Alignment.topLeft,
          child: SizedBox(
            width: _width,
            child: Container(
              constraints: BoxConstraints(maxHeight: _maxHeight),
              decoration: s.panel(c, border: c.borderStrong),
              child: s.clip(
                SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final e in widget.options.entries)
                        _MenuRow(
                          label: e.value,
                          selected: e.key == widget.value,
                          onTap: () {
                            widget.onChanged(e.key);
                            _close();
                          },
                        ),
                    ],
                  ),
                ),
                s.radius,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _MenuRow extends StatefulWidget {
  const _MenuRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_MenuRow> createState() => _MenuRowState();
}

class _MenuRowState extends State<_MenuRow> {
  bool _hover = false;

  @override
  void initState() {
    super.initState();
    // A long list opens at the choice already made. Only the list moves, not
    // the page under it.
    if (!widget.selected) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.maybeOf(context)?.position
          .ensureVisible(context.findRenderObject()!, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Semantics(
        button: true,
        selected: widget.selected,
        label: widget.label,
        excludeSemantics: true,
        onTap: widget.onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: SuSpace.s4),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: _hover || widget.selected ? c.layerRaised : _clear,
              border: Border(
                left: BorderSide(
                  color: widget.selected ? c.accent : _clear,
                  width: 3,
                ),
              ),
            ),
            child: Text(
              widget.label,
              style: SuType.body(c).copyWith(
                fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Icon button ─────────────────────────

class SuIconButton extends StatefulWidget {
  const SuIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;

  @override
  State<SuIconButton> createState() => _SuIconButtonState();
}

class _SuIconButtonState extends State<SuIconButton> {
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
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
          onTap: widget.onPressed,
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _hover && enabled ? c.layerRaised : null,
              borderRadius: SuTheme.styleOf(context)
                  .corners(SuTheme.styleOf(context).controlRadius),
            ),
            foregroundDecoration: _focus
                ? SuTheme.styleOf(context).outline(c.focus)
                : null,
            child: Icon(
              widget.icon,
              size: 20,
              color: enabled ? c.text : c.borderStrong,
            ),
          ),
        ),
      ),
    );
  }
}
