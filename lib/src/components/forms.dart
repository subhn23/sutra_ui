import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../accent.dart';
import '../inputs.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'panels.dart';
import 'pressable.dart';

/// Label, optional info popover, and helper or error text around any control.
class SuField extends StatelessWidget {
  const SuField({
    super.key,
    required this.label,
    required this.child,
    this.info,
    this.helper,
    this.errorText,
    this.required = false,
  });

  final String label;
  final Widget child;
  final String? info;
  final String? helper;
  final String? errorText;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final note = errorText ?? helper;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                required ? '$label (required)' : label,
                style: SuType.caption(c),
              ),
            ),
            if (info != null) SuInfoLabel(label: label, info: info!),
          ],
        ),
        const SizedBox(height: SuSpace.s1),
        child,
        if (note != null)
          Semantics(
            liveRegion: errorText != null,
            child: Padding(
              padding: const EdgeInsets.only(top: SuSpace.s1),
              child: Text(
                note,
                style: SuType.caption(c)
                    .copyWith(color: errorText != null ? c.negative : null),
              ),
            ),
          ),
      ],
    );
  }
}

/// An information button that explains [label].
class SuInfoLabel extends StatelessWidget {
  const SuInfoLabel({super.key, required this.label, required this.info});

  final String label;
  final String info;

  @override
  Widget build(BuildContext context) => SuPopover(
    width: 240,
    contentBuilder: (context, _) => Padding(
      padding: const EdgeInsets.all(SuSpace.s3),
      child: Text(info, style: SuType.subtle(SuTheme.of(context))),
    ),
    anchorBuilder: (context, toggle, _) => SuIconButton(
      icon: LucideIcons.info,
      semanticLabel: 'About $label',
      onPressed: toggle,
    ),
  );
}

/// A text field with a search icon and a clear button.
class SuSearchField extends StatefulWidget {
  const SuSearchField({
    super.key,
    this.label = 'Search',
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<SuSearchField> createState() => _SuSearchFieldState();
}

class _SuSearchFieldState extends State<SuSearchField> {
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SuTextField(
    controller: _text,
    label: widget.label,
    onChanged: widget.onChanged,
    onSubmitted: widget.onSubmitted,
    textInputAction: TextInputAction.search,
    trailing: _text.text.isEmpty
        ? SizedBox(
            width: 48,
            height: 48,
            child: Icon(
              LucideIcons.search,
              size: 18,
              color: SuTheme.of(context).textSubtle,
            ),
          )
        : SuIconButton(
            icon: LucideIcons.x,
            semanticLabel: 'Clear search',
            onPressed: () {
              _text.clear();
              widget.onChanged?.call('');
            },
          ),
  );
}

/// A text field that suggests from [options] as the user types.
class SuComboBox extends StatefulWidget {
  const SuComboBox({
    super.key,
    required this.label,
    required this.options,
    required this.onSelected,
  });

  final String label;
  final List<String> options;
  final ValueChanged<String> onSelected;

  @override
  State<SuComboBox> createState() => _SuComboBoxState();
}

class _SuComboBoxState extends State<SuComboBox> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return LayoutBuilder(
      builder: (context, box) => RawAutocomplete<String>(
        textEditingController: _text,
        focusNode: _focus,
        optionsBuilder: (v) => widget.options.where(
          (o) => o.toLowerCase().contains(v.text.toLowerCase()),
        ),
        onSelected: widget.onSelected,
        fieldViewBuilder: (_, controller, focus, submit) => SuTextField(
          controller: controller,
          focusNode: focus,
          label: widget.label,
          onSubmitted: (_) => submit(),
        ),
        optionsViewBuilder: (context, select, options) {
          final highlighted = AutocompleteHighlightedOption.of(context);
          final list = options.toList();
          return Align(
            alignment: Alignment.topLeft,
            child: Container(
              width: box.maxWidth,
              constraints: const BoxConstraints(maxHeight: 240),
              decoration: SuTheme.styleOf(context)
                  .panel(c, border: c.borderStrong),
              clipBehavior: SuTheme.styleOf(context).radius == 0
                  ? Clip.none
                  : Clip.antiAlias,
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: list.length,
                itemBuilder: (_, i) => SuPressable(
                  label: list[i],
                  selected: i == highlighted,
                  onPressed: () => select(list[i]),
                  builder: (_, s) => Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 48),
                    color: s.hover || i == highlighted
                        ? c.layerRaised
                        : suClear,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: SuSpace.s4),
                    child: Text(list[i], style: SuType.body(c)),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A number with decrease and increase buttons. Arrow keys also step.
class SuSpinButton extends StatelessWidget {
  const SuSpinButton({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  void _by(int d) {
    final next = (value + d).clamp(min, max);
    if (next != value) onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _by(step),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _by(-step),
      },
      child: Container(
        decoration: SuTheme.styleOf(context).control(c),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SuIconButton(
              icon: LucideIcons.minus,
              semanticLabel: 'Decrease $label',
              onPressed: value > min ? () => _by(-step) : null,
            ),
            Semantics(
              label: label,
              value: '$value',
              liveRegion: true,
              excludeSemantics: true,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 56),
                child: Text(
                  '$value',
                  textAlign: TextAlign.center,
                  style: SuType.code(c),
                ),
              ),
            ),
            SuIconButton(
              icon: LucideIcons.plus,
              semanticLabel: 'Increase $label',
              onPressed: value < max ? () => _by(step) : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// A selectable or removable tag.
class SuChip extends StatelessWidget {
  const SuChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onPressed,
    this.onDeleted,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final fg = selected ? c.background : c.text;
    final style = SuTheme.styleOf(context);
    return Container(
      decoration: style.control(c, color: selected ? c.text : c.layer),
      clipBehavior: style.controlRadius == 0 ? Clip.none : Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SuPressable(
              label: label,
              selected: selected,
              onPressed: onPressed,
              builder: (_, _) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: SuSpace.s3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected) ...[
                      Icon(LucideIcons.check, size: 16, color: fg),
                      const SizedBox(width: SuSpace.s1),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: SuType.subtle(c).copyWith(color: fg),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (onDeleted != null)
            SuPressable(
              label: 'Remove $label',
              onPressed: onDeleted,
              builder: (_, _) => Icon(LucideIcons.x, size: 16, color: fg),
            ),
        ],
      ),
    );
  }
}

/// Picks several values from [options]; chosen ones appear as chips.
class SuTagPicker extends StatelessWidget {
  const SuTagPicker({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) => SuField(
    label: label,
    child: Wrap(
      spacing: SuSpace.s2,
      runSpacing: SuSpace.s2,
      children: [
        for (final s in selected)
          SuChip(
            label: s,
            onDeleted: () => onChanged({...selected}..remove(s)),
          ),
        SuMenu(
          items: [
            for (final o in options)
              if (!selected.contains(o))
                SuMenuItem(
                  label: o,
                  onPressed: () => onChanged({...selected, o}),
                ),
          ],
          anchorBuilder: (_, toggle, _) => SuButton(
            label: 'Add',
            kind: SuButtonKind.tertiary,
            icon: LucideIcons.plus,
            onPressed: selected.length < options.length ? toggle : null,
          ),
        ),
      ],
    ),
  );
}

/// Star rating. A null [onChanged] makes it read only.
class SuRating extends StatelessWidget {
  const SuRating({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
    this.max = 5,
  });

  final String label;
  final int value;
  final int max;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    Widget star(int i) => CustomPaint(
      size: const Size.square(24),
      painter: _StarPainter(
        filled: i <= value,
        color: i <= value ? c.accentText : c.borderStrong,
      ),
    );
    final stars = [for (var i = 1; i <= max; i++) i];
    if (onChanged == null) {
      return Semantics(
        label: '$label: $value of $max',
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [for (final i in stars) star(i)],
        ),
      );
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Wrap(
        children: [
          for (final i in stars)
            SuPressable(
              label: '$i of $max',
              selected: i == value,
              onPressed: () => onChanged!(i),
              // The border marks selection for people who cannot see colour.
              builder: (_, _) => Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: i == value ? c.accent : suClear,
                      width: 3,
                    ),
                  ),
                ),
                child: star(i),
              ),
            ),
        ],
      ),
    );
  }
}

/// A solid or outlined five-pointed star, so that the two differ by shape and
/// not only by colour.
class _StarPainter extends CustomPainter {
  const _StarPainter({required this.filled, required this.color});

  final bool filled;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = size.width / 2 * (i.isEven ? 0.95 : 0.42);
      final p = centre + Offset.fromDirection(math.pi * (i / 5 - 0.5), r);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path..close(),
      Paint()
        ..color = color
        ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.filled != filled || old.color != color;
}

/// Selects a lower and upper bound with two sliders that cannot cross.
class SuRangeSlider extends StatelessWidget {
  const SuRangeSlider({
    super.key,
    required this.label,
    required this.start,
    required this.end,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
  });

  final String label;
  final double start;
  final double end;
  final double min;
  final double max;
  final int? divisions;
  final void Function(double start, double end) onChanged;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ${start.round()} to ${end.round()}',
          style: SuType.caption(c),
        ),
        SuSlider(
          label: '$label minimum',
          value: start,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: (v) => onChanged(v > end ? end : v, end),
        ),
        SuSlider(
          label: '$label maximum',
          value: end,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: (v) => onChanged(start, v < start ? start : v),
        ),
      ],
    );
  }
}

/// Hex entry plus hue, saturation and brightness sliders.
class SuColorPicker extends StatefulWidget {
  const SuColorPicker({
    super.key,
    required this.color,
    required this.onChanged,
  });

  final Color color;
  final ValueChanged<Color> onChanged;

  @override
  State<SuColorPicker> createState() => _SuColorPickerState();
}

class _SuColorPickerState extends State<SuColorPicker> {
  late final _hex = TextEditingController(
    text: SuAccentColor.toHex(widget.color),
  );
  late HSVColor _hsv = HSVColor.fromColor(widget.color);
  bool _invalid = false;

  @override
  void didUpdateWidget(SuColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.color != old.color &&
        SuAccentColor.tryParseHex(_hex.text) != widget.color) {
      _hsv = HSVColor.fromColor(widget.color);
      _hex.text = SuAccentColor.toHex(widget.color);
      _invalid = false;
    }
  }

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _slide(HSVColor v) {
    setState(() {
      _hsv = v;
      _invalid = false;
      _hex.text = SuAccentColor.toHex(v.toColor());
    });
    widget.onChanged(v.toColor());
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    Widget slider(String name, double v, double max, ValueChanged<double> f) =>
        SuSlider(label: name, value: v, min: 0, max: max, onChanged: f);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: _hsv.toColor(),
            border: Border.all(color: c.borderStrong),
          ),
        ),
        const SizedBox(height: SuSpace.s2),
        SuTextField(
          controller: _hex,
          label: 'Hex colour',
          errorText: _invalid ? 'Enter a hex colour such as #0F62FE' : null,
          onChanged: (text) {
            final parsed = SuAccentColor.tryParseHex(text);
            setState(() {
              _invalid = parsed == null;
              if (parsed != null) _hsv = HSVColor.fromColor(parsed);
            });
            if (parsed != null) widget.onChanged(parsed);
          },
        ),
        slider('Hue', _hsv.hue, 359, (v) => _slide(_hsv.withHue(v))),
        slider(
          'Saturation',
          _hsv.saturation * 100,
          100,
          (v) => _slide(_hsv.withSaturation(v / 100)),
        ),
        slider(
          'Brightness',
          _hsv.value * 100,
          100,
          (v) => _slide(_hsv.withValue(v / 100)),
        ),
      ],
    );
  }
}

/// A text field that takes part in a [Form]: validate, save and reset.
class SuTextFormField extends FormField<String> {
  SuTextFormField({
    super.key,
    required String label,
    super.validator,
    super.onSaved,
    String super.initialValue = '',
    String? helper,
    bool obscure = false,
  }) : super(
         builder: (field) => _FormText(
           field: field,
           label: label,
           helper: helper,
           obscure: obscure,
         ),
       );
}

class _FormText extends StatefulWidget {
  const _FormText({
    required this.field,
    required this.label,
    required this.helper,
    required this.obscure,
  });

  final FormFieldState<String> field;
  final String label;
  final String? helper;
  final bool obscure;

  @override
  State<_FormText> createState() => _FormTextState();
}

class _FormTextState extends State<_FormText> {
  late final _text = TextEditingController(text: widget.field.value);

  @override
  void didUpdateWidget(_FormText old) {
    super.didUpdateWidget(old);
    // Form.reset() changes the value without typing.
    if (_text.text != widget.field.value) _text.text = widget.field.value ?? '';
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SuTextField(
    controller: _text,
    label: widget.label,
    helper: widget.helper,
    obscure: widget.obscure,
    errorText: widget.field.errorText,
    onChanged: widget.field.didChange,
  );
}
