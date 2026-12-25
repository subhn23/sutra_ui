import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../inputs.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'pressable.dart';

/// Builds the control that opens a popover.
typedef SuAnchorBuilder = Widget Function(
  BuildContext context,
  VoidCallback toggle,
  bool open,
);

/// Content anchored to a control. Closes on outside tap or Escape.
class SuPopover extends StatefulWidget {
  const SuPopover({
    super.key,
    required this.anchorBuilder,
    required this.contentBuilder,
    this.width = 280,
    this.initiallyOpen = false,
  });

  final SuAnchorBuilder anchorBuilder;
  final Widget Function(BuildContext context, VoidCallback close)
  contentBuilder;
  final double width;
  final bool initiallyOpen;

  @override
  State<SuPopover> createState() => _SuPopoverState();
}

class _SuPopoverState extends State<SuPopover> {
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  FocusNode? _returnTo;

  @override
  void initState() {
    super.initState();
    if (widget.initiallyOpen) _portal.show();
  }

  void _close() {
    if (!_portal.isShowing) return;
    setState(_portal.hide);
    _returnTo?.requestFocus();
  }

  void _toggle() {
    if (_portal.isShowing) return _close();
    _returnTo = FocusManager.instance.primaryFocus;
    setState(_portal.show);
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return TapRegion(
      groupId: this,
      child: CompositedTransformTarget(
        link: _link,
        child: OverlayPortal(
          controller: _portal,
          overlayChildBuilder: (ctx) {
            // Open leftwards when the anchor is near the right edge.
            final box = context.findRenderObject() as RenderBox?;
            final left = box != null && box.hasSize
                ? box.localToGlobal(Offset.zero).dx
                : 0.0;
            final flip = left + widget.width > MediaQuery.sizeOf(ctx).width;
            return CompositedTransformFollower(
              link: _link,
              targetAnchor: flip ? Alignment.bottomRight : Alignment.bottomLeft,
              followerAnchor: flip ? Alignment.topRight : Alignment.topLeft,
              child: Align(
                alignment: flip ? Alignment.topRight : Alignment.topLeft,
                child: TapRegion(
                  groupId: this,
                  onTapOutside: (_) => _close(),
                  child: CallbackShortcuts(
                    bindings: {
                      const SingleActivator(LogicalKeyboardKey.escape): _close,
                    },
                    child: FocusScope(
                      autofocus: true,
                      child: Container(
                        width: widget.width,
                        decoration: SuTheme.styleOf(context)
                            .panel(c, border: c.borderStrong),
                        child: DefaultTextStyle(
                          style: SuType.body(c),
                          child: widget.contentBuilder(ctx, _close),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
          child: widget.anchorBuilder(context, _toggle, _portal.isShowing),
        ),
      ),
    );
  }
}

class SuMenuItem {
  const SuMenuItem({required this.label, required this.onPressed, this.icon});
  final String label;
  final IconData? icon;

  /// Null disables the item.
  final VoidCallback? onPressed;
}

/// A list of actions in a popover. Arrow keys move between items.
class SuMenu extends StatelessWidget {
  const SuMenu({
    super.key,
    required this.items,
    required this.anchorBuilder,
    this.width = 240,
  });

  final List<SuMenuItem> items;
  final SuAnchorBuilder anchorBuilder;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return SuPopover(
      width: width,
      anchorBuilder: anchorBuilder,
      contentBuilder: (context, close) => CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
              FocusManager.instance.primaryFocus?.nextFocus(),
          const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
              FocusManager.instance.primaryFocus?.previousFocus(),
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++)
              SuPressable(
                label: items[i].label,
                autofocus: i == 0,
                onPressed: items[i].onPressed == null
                    ? null
                    : () {
                        close();
                        items[i].onPressed!();
                      },
                builder: (_, s) {
                  final fg = items[i].onPressed == null
                      ? c.borderStrong
                      : c.text;
                  return Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 48),
                    color: s.hover || s.focus ? c.layerRaised : suClear,
                    padding: const EdgeInsets.symmetric(horizontal: SuSpace.s4),
                    child: Row(
                      children: [
                        if (items[i].icon != null) ...[
                          Icon(items[i].icon, size: 18, color: fg),
                          const SizedBox(width: SuSpace.s3),
                        ],
                        Expanded(
                          child: Text(
                            items[i].label,
                            style: SuType.body(c).copyWith(color: fg),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// A popover that introduces a feature.
class SuTeachingPopover extends StatelessWidget {
  const SuTeachingPopover({
    super.key,
    required this.title,
    required this.message,
    required this.anchorBuilder,
    this.initiallyOpen = false,
  });

  final String title;
  final String message;
  final SuAnchorBuilder anchorBuilder;
  final bool initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return SuPopover(
      width: 320,
      initiallyOpen: initiallyOpen,
      anchorBuilder: anchorBuilder,
      contentBuilder: (context, close) => Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: c.accent, width: 4)),
        ),
        padding: const EdgeInsets.all(SuSpace.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: SuTheme.styleOf(context).heading(SuType.heading(c)),
            ),
            const SizedBox(height: SuSpace.s2),
            Text(message, style: SuType.subtle(c)),
            const SizedBox(height: SuSpace.s4),
            SuButton(label: 'Got it', onPressed: close),
          ],
        ),
      ),
    );
  }
}

Future<T?> _showSuPanel<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  required Alignment alignment,
}) {
  final colors = SuTheme.of(context);
  final style = SuTheme.styleOf(context);
  return Navigator.of(context).push<T>(
    RawDialogRoute<T>(
      barrierLabel: 'Dismiss',
      barrierColor: colors.background.withValues(alpha: 0.72),
      transitionDuration: const Duration(milliseconds: 180),
      transitionBuilder: (ctx, a, _, child) {
        if (MediaQuery.disableAnimationsOf(ctx)) return child;
        return SlideTransition(
          position: Tween<Offset>(
            begin: Offset(alignment.x, alignment.y),
            end: Offset.zero,
          ).animate(a),
          child: child,
        );
      },
      pageBuilder: (ctx, _, _) {
        final side = alignment.x != 0;
        final size = MediaQuery.sizeOf(ctx);
        return SuTheme(
          colors: colors,
          style: style,
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): () =>
                  Navigator.of(ctx).maybePop(),
            },
            child: Focus(
              autofocus: true,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(ctx).bottom,
                ),
                child: Align(
                  alignment: alignment,
                  child: Semantics(
                    scopesRoute: true,
                    namesRoute: true,
                    explicitChildNodes: true,
                    label: title,
                    child: Container(
                      width: side
                          ? (size.width - 56).clamp(0.0, 360.0)
                          : size.width,
                      height: side ? size.height : null,
                      constraints: side
                          ? null
                          : BoxConstraints(maxHeight: size.height * 0.75),
                      decoration: BoxDecoration(
                        color: colors.layer,
                        border: Border.all(
                          color: colors.borderStrong,
                          width: SuTheme.styleOf(context).line,
                        ),
                      ),
                      child: SafeArea(
                        child: Column(
                          mainAxisSize: side
                              ? MainAxisSize.max
                              : MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(SuSpace.s4),
                                    child: Text(
                                      title,
                                      style: SuTheme.styleOf(context)
                                          .heading(SuType.heading(colors)),
                                    ),
                                  ),
                                ),
                                SuIconButton(
                                  icon: LucideIcons.x,
                                  semanticLabel: 'Close',
                                  onPressed: () => Navigator.of(ctx).maybePop(),
                                ),
                              ],
                            ),
                            Flexible(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(SuSpace.s4),
                                child: DefaultTextStyle(
                                  style: SuType.body(colors),
                                  child: Builder(builder: builder),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// A panel that slides up from the bottom edge.
Future<T?> showSuSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => _showSuPanel<T>(
  context,
  title: title,
  builder: builder,
  alignment: Alignment.bottomCenter,
);

/// A panel that slides in from a side edge over the page.
Future<T?> showSuDrawer<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  bool start = false,
}) => _showSuPanel<T>(
  context,
  title: title,
  builder: builder,
  alignment: start ? Alignment.centerLeft : Alignment.centerRight,
);

class SuCommand {
  const SuCommand({required this.label, required this.onRun});
  final String label;
  final VoidCallback onRun;
}

/// Opens a filterable list of commands. Enter runs the first match.
Future<void> showSuCommandPalette(
  BuildContext context, {
  required List<SuCommand> commands,
}) async {
  final picked = await _showSuPanel<SuCommand>(
    context,
    title: 'Commands',
    alignment: Alignment.topCenter,
    builder: (_) => _Palette(commands: commands),
  );
  picked?.onRun();
}

class _Palette extends StatefulWidget {
  const _Palette({required this.commands});
  final List<SuCommand> commands;

  @override
  State<_Palette> createState() => _PaletteState();
}

class _PaletteState extends State<_Palette> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final matches = [
      for (final m in widget.commands)
        if (m.label.toLowerCase().contains(_query.toLowerCase())) m,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SuTextField(
          label: 'Search commands',
          autofocus: true,
          onChanged: (v) => setState(() => _query = v),
          onSubmitted: (_) {
            if (matches.isNotEmpty) Navigator.of(context).pop(matches.first);
          },
        ),
        if (matches.isEmpty)
          Padding(
            padding: const EdgeInsets.all(SuSpace.s4),
            child: Text('No matching commands', style: SuType.subtle(c)),
          ),
        for (final m in matches)
          SuPressable(
            label: m.label,
            onPressed: () => Navigator.of(context).pop(m),
            builder: (_, s) => Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 48),
              color: s.hover ? c.layerRaised : suClear,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: SuSpace.s4),
              child: Text(m.label, style: SuType.body(c)),
            ),
          ),
      ],
    );
  }
}
