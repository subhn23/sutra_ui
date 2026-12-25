import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'accent.dart';
import 'display.dart';
import 'inputs.dart';
import 'tokens.dart';
import 'widgets.dart';

// ───────────────────────── Dialog ─────────────────────────

/// Shows [builder] in a modal route with a scrim. Tapping the scrim or
/// pressing Escape pops with null.
Future<T?> showSuDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final colors = SuTheme.of(context);
  final style = SuTheme.styleOf(context);
  return Navigator.of(context).push<T>(
    RawDialogRoute<T>(
      barrierDismissible: barrierDismissible,
      barrierLabel: 'Dismiss',
      barrierColor: colors.background.withValues(alpha: 0.72),
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (ctx, _, _) => SuTheme(
        colors: colors,
        style: style,
        child: Shortcuts(
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
          },
          child: Actions(
            actions: {
              DismissIntent: CallbackAction<DismissIntent>(
                onInvoke: (_) {
                  if (barrierDismissible) Navigator.of(ctx).maybePop();
                  return null;
                },
              ),
            },
            child: Focus(
              autofocus: true,
              child: Padding(
                // Keep dialogs (often holding a text field) above the keyboard.
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(ctx).bottom,
                ),
                child: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Builder(builder: builder),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class SuDialog extends StatelessWidget {
  const SuDialog({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.maxWidth = 480,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      label: title,
      explicitChildNodes: true,
      child: Padding(
        padding: const EdgeInsets.all(SuSpace.s4),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Container(
            decoration: SuTheme.styleOf(context)
                .panel(c, border: c.borderStrong),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    SuSpace.s5,
                    SuSpace.s5,
                    SuSpace.s5,
                    SuSpace.s3,
                  ),
                  child: Text(
                    title,
                    style: SuTheme.styleOf(context).heading(SuType.title(c)),
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: SuSpace.s5),
                    child: DefaultTextStyle(
                      style: SuType.body(c),
                      child: child,
                    ),
                  ),
                ),
                const SizedBox(height: SuSpace.s5),
                if (actions.isNotEmpty)
                  Wrap(alignment: WrapAlignment.end, children: actions),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Toast ─────────────────────────

/// Shows a transient notification at the bottom of the screen.
/// Returns a function that dismisses it early.
VoidCallback showSuToast(
  BuildContext context,
  String message, {
  SuStatus status = SuStatus.info,
  Duration duration = const Duration(seconds: 4),
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final colors = SuTheme.of(context);
  final style = SuTheme.styleOf(context);
  late OverlayEntry entry;
  Timer? timer;
  var removed = false;
  void dismiss() {
    if (removed) return;
    removed = true;
    timer?.cancel();
    entry.remove();
    entry.dispose();
  }

  entry = OverlayEntry(
    builder: (_) => SuTheme(
      colors: colors,
      style: style,
      child: Positioned(
        left: SuSpace.s4,
        right: SuSpace.s4,
        bottom: SuSpace.s6,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(
                  color: colors.borderStrong,
                  width: style.line,
                ),
                borderRadius: style.corners(style.controlRadius),
                boxShadow: style.shadow(colors, style.shadowOffset),
              ),
              child: SuNotification(
                status: status,
                title: message,
                onClose: dismiss,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  timer = Timer(duration, dismiss);
  return dismiss;
}

// ───────────────────────── Tooltip ─────────────────────────

class SuTooltip extends StatefulWidget {
  const SuTooltip({super.key, required this.message, required this.child});

  final String message;
  final Widget child;

  @override
  State<SuTooltip> createState() => _SuTooltipState();
}

class _SuTooltipState extends State<SuTooltip> {
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  Timer? _timer;

  void _enter() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) _portal.show();
    });
  }

  void _exit() {
    _timer?.cancel();
    if (_portal.isShowing) _portal.hide();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return MouseRegion(
      onEnter: (_) => _enter(),
      onExit: (_) => _exit(),
      child: CompositedTransformTarget(
        link: _link,
        child: OverlayPortal(
          controller: _portal,
          overlayChildBuilder: (_) => CompositedTransformFollower(
            link: _link,
            targetAnchor: Alignment.bottomCenter,
            followerAnchor: Alignment.topCenter,
            offset: const Offset(0, SuSpace.s1),
            child: Align(
              alignment: Alignment.topCenter,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SuSpace.s3,
                    vertical: SuSpace.s2,
                  ),
                  decoration: BoxDecoration(
                    color: c.secondary,
                    borderRadius: SuTheme.styleOf(context)
                        .corners(SuTheme.styleOf(context).controlRadius),
                  ),
                  child: Text(
                    widget.message,
                    style: SuType.caption(c).copyWith(color: c.onSecondary),
                  ),
                ),
              ),
            ),
          ),
          child: Semantics(tooltip: widget.message, child: widget.child),
        ),
      ),
    );
  }
}

// ───────────────────────── Accent picker ─────────────────────────

/// The user's chosen accent: a preset id or `custom` with its own seed.
@immutable
class SuAccentChoice {
  const SuAccentChoice({required this.id, required this.seed});

  factory SuAccentChoice.preset(SuAccentPalette p) =>
      SuAccentChoice(id: p.id, seed: p.seed);
  factory SuAccentChoice.custom(Color seed) =>
      SuAccentChoice(id: 'custom', seed: seed);

  final String id;
  final Color seed;

  bool get isCustom => id == 'custom';

  @override
  bool operator ==(Object other) =>
      other is SuAccentChoice && other.id == id && other.seed == seed;

  @override
  int get hashCode => Object.hash(id, seed);
}

class SuAccentPicker extends StatelessWidget {
  const SuAccentPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final SuAccentChoice selected;
  final ValueChanged<SuAccentChoice> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final brightness = MediaQuery.maybePlatformBrightnessOf(context);
    Widget swatch({
      required Key key,
      required String name,
      required Color color,
      required bool isSelected,
      required VoidCallback onTap,
      Widget? child,
    }) {
      return Semantics(
        button: true,
        selected: isSelected,
        label: name,
        excludeSemantics: true,
        onTap: onTap,
        child: GestureDetector(
          key: key,
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Container(
              width: 48,
              height: 48,
              margin: const EdgeInsets.only(
                right: SuSpace.s2,
                bottom: SuSpace.s2,
              ),
              decoration: BoxDecoration(
                color: color,
                border: Border.all(
                  color: isSelected ? c.text : c.border,
                  width: isSelected ? 3 : 1,
                ),
              ),
              alignment: Alignment.center,
              child: isSelected
                  ? Icon(
                      LucideIcons.check,
                      key: const Key('accent-selected'),
                      size: 22,
                      color: color.computeLuminance() > 0.4
                          ? const Color(0xFF161616)
                          : const Color(0xFFFFFFFF),
                    )
                  : child,
            ),
          ),
        ),
      );
    }

    // Use the colour that would result in the active theme for the swatch.
    final b = brightness ?? Brightness.light;
    Color shown(Color seed) => SuColors.forAccent(seed, b).accent;

    return Wrap(
      children: [
        for (final p in SuAccents.all)
          swatch(
            key: Key('accent-${p.id}'),
            name: p.name,
            color: shown(p.seed),
            isSelected: selected.id == p.id,
            onTap: () => onChanged(SuAccentChoice.preset(p)),
          ),
        swatch(
          key: const Key('accent-custom'),
          name: 'Custom colour',
          color: selected.isCustom ? shown(selected.seed) : c.layerRaised,
          isSelected: selected.isCustom,
          onTap: () async {
            final picked = await showSuDialog<Color>(
              context,
              builder: (_) => _CustomAccentDialog(initial: selected.seed),
            );
            if (picked != null) onChanged(SuAccentChoice.custom(picked));
          },
          child: Icon(LucideIcons.pipette, size: 22, color: c.text),
        ),
      ],
    );
  }
}

class _CustomAccentDialog extends StatefulWidget {
  const _CustomAccentDialog({required this.initial});
  final Color initial;

  @override
  State<_CustomAccentDialog> createState() => _CustomAccentDialogState();
}

class _CustomAccentDialogState extends State<_CustomAccentDialog> {
  late final TextEditingController _hex = TextEditingController(
    text: SuAccentColor.toHex(widget.initial),
  );
  late HSVColor _hsv = HSVColor.fromColor(widget.initial);

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  Color? get _parsed => SuAccentColor.tryParseHex(_hex.text);

  void _fromHex(String v) {
    final c = SuAccentColor.tryParseHex(v);
    setState(() {
      if (c != null) _hsv = HSVColor.fromColor(c);
    });
  }

  void _fromSliders(HSVColor v) {
    setState(() {
      _hsv = v;
      _hex.text = SuAccentColor.toHex(v.toColor());
    });
  }

  @override
  Widget build(BuildContext context) {
    final preview = _parsed ?? _hsv.toColor();
    final resolved = SuColors.forAccent(
      preview,
      MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light,
    );
    final invalid = _parsed == null;
    return SuDialog(
      title: 'Custom accent',
      actions: [
        SuButton(
          key: const Key('accent-cancel'),
          label: 'Cancel',
          kind: SuButtonKind.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        SuButton(
          key: const Key('accent-apply'),
          label: 'Apply',
          onPressed: invalid ? null : () => Navigator.of(context).pop(_parsed),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SuTextField(
            key: const Key('accent-hex'),
            controller: _hex,
            label: 'Hex colour',
            errorText: invalid ? 'Enter a hex colour such as #0F62FE' : null,
            onChanged: _fromHex,
          ),
          const SizedBox(height: SuSpace.s4),
          SuSlider(
            label: 'Hue',
            value: _hsv.hue,
            min: 0,
            max: 359,
            onChanged: (v) => _fromSliders(_hsv.withHue(v)),
          ),
          SuSlider(
            label: 'Saturation',
            value: _hsv.saturation * 100,
            min: 0,
            max: 100,
            onChanged: (v) => _fromSliders(_hsv.withSaturation(v / 100)),
          ),
          SuSlider(
            label: 'Brightness',
            value: _hsv.value * 100,
            min: 0,
            max: 100,
            onChanged: (v) => _fromSliders(_hsv.withValue(v / 100)),
          ),
          const SizedBox(height: SuSpace.s3),
          Container(
            key: const Key('accent-preview'),
            height: 48,
            alignment: Alignment.center,
            color: resolved.accent,
            child: Text(
              'Preview',
              style: SuType.body(resolved).copyWith(color: resolved.onAccent),
            ),
          ),
        ],
      ),
    );
  }
}
