import 'package:flutter/widgets.dart';

import '../tokens.dart';

const suClear = Color(0x00000000);

/// Hover and focus state of a [SuPressable].
typedef SuPressState = ({bool hover, bool focus});

/// Shared tap, keyboard, focus and semantics handling. Internal to the package.
class SuPressable extends StatefulWidget {
  const SuPressable({
    super.key,
    required this.label,
    required this.onPressed,
    required this.builder,
    this.selected,
    this.expanded,
    this.checked,
    this.button = true,
    this.link = false,
    this.autofocus = false,
    this.focusNode,
    this.minSize = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget Function(BuildContext context, SuPressState state) builder;
  final bool? selected;
  final bool? expanded;
  final bool? checked;
  final bool button;
  final bool link;
  final bool autofocus;
  final FocusNode? focusNode;

  /// Smallest width and height of the target.
  final double minSize;

  @override
  State<SuPressable> createState() => _SuPressableState();
}

class _SuPressableState extends State<SuPressable> {
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final enabled = widget.onPressed != null;
    return Semantics(
      container: true,
      button: widget.button && widget.checked == null,
      link: widget.link,
      enabled: enabled,
      selected: widget.selected,
      expanded: widget.expanded,
      checked: widget.checked,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: FocusableActionDetector(
        enabled: enabled,
        autofocus: widget.autofocus,
        focusNode: widget.focusNode,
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
            foregroundDecoration: _focus
                ? BoxDecoration(border: Border.all(color: c.focus, width: 2))
                : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: widget.minSize,
                minHeight: widget.minSize,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: widget.builder(context, (
                  hover: _hover && enabled,
                  focus: _focus,
                )),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
