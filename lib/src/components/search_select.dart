import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../inputs.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'forms.dart';
import 'panels.dart';
import 'pressable.dart';

/// One choice in a [SuSearchSelect]. Two options are equal when their values
/// are.
@immutable
class SuOption<T> {
  const SuOption(this.value, this.label, {this.group});

  final T value;
  final String label;

  /// Options that share a group are listed under its name.
  final String? group;

  @override
  bool operator ==(Object other) =>
      other is SuOption<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// A searchable dropdown that accepts only listed values.
///
/// Give [options] for a list filtered on the device, or [load] to fetch
/// matches for each query.
class SuSearchSelect<T> extends StatelessWidget {
  const SuSearchSelect({
    super.key,
    required this.label,
    required this.selected,
    required this.onChanged,
    this.options = const [],
    this.load,
    this.multiple = false,
    this.debounce = const Duration(milliseconds: 250),
  });

  final String label;
  final List<SuOption<T>> selected;
  final ValueChanged<List<SuOption<T>>> onChanged;
  final List<SuOption<T>> options;
  final Future<List<SuOption<T>>> Function(String query)? load;
  final bool multiple;

  /// How long typing must pause before [load] is called.
  final Duration debounce;

  @override
  Widget build(BuildContext context) => SuField(
    label: label,
    child: LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth.clamp(0.0, 480.0);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SuPopover(
              width: width,
              contentBuilder: (context, close) =>
                  _Search<T>(select: this, selected: selected, close: close),
              anchorBuilder: (context, toggle, open) {
                final c = SuTheme.of(context);
                final summary = selected.isEmpty
                    ? 'Select'
                    : multiple
                    ? '${selected.length} selected'
                    : selected.first.label;
                return SuPressable(
                  label: '$label: $summary',
                  expanded: open,
                  onPressed: toggle,
                  builder: (_, _) => Container(
                    width: width,
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.symmetric(horizontal: SuSpace.s4),
                    decoration: BoxDecoration(
                      color: c.layerRaised,
                      border: Border(bottom: BorderSide(color: c.borderStrong)),
                    ),
                    child: Row(
                      children: [
                        Expanded(child: Text(summary, style: SuType.body(c))),
                        Icon(
                          LucideIcons.chevronsUpDown,
                          size: 18,
                          color: c.text,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            if (multiple && selected.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: SuSpace.s2),
                child: Wrap(
                  spacing: SuSpace.s2,
                  runSpacing: SuSpace.s2,
                  children: [
                    for (final o in selected)
                      SuChip(
                        label: o.label,
                        onDeleted: () => onChanged([...selected]..remove(o)),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _Search<T> extends StatefulWidget {
  const _Search({
    required this.select,
    required this.selected,
    required this.close,
  });

  final SuSearchSelect<T> select;
  final List<SuOption<T>> selected;
  final VoidCallback close;

  @override
  State<_Search<T>> createState() => _SearchState<T>();
}

class _SearchState<T> extends State<_Search<T>> {
  final _focus = FocusNode();
  Timer? _timer;
  List<SuOption<T>> _matches = const [];
  String _query = '';
  int _at = 0;
  int _request = 0;
  bool _busy = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.select.load == null) {
      _matches = _filter('');
    } else {
      _busy = true;
      _fetch('');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _focus.dispose();
    super.dispose();
  }

  List<SuOption<T>> _filter(String q) {
    final found = [
      for (final o in widget.select.options)
        if (o.label.toLowerCase().contains(q.toLowerCase())) o,
    ];
    // Keep groups together, in the order each first appears.
    final groups = <String?, List<SuOption<T>>>{};
    for (final o in found) {
      groups.putIfAbsent(o.group, () => []).add(o);
    }
    return [for (final g in groups.values) ...g];
  }

  Future<void> _fetch(String q) async {
    final request = ++_request;
    try {
      final found = await widget.select.load!(q);
      // A slower, older answer must not replace a newer one.
      if (!mounted || request != _request) return;
      setState(() {
        _matches = found;
        _busy = false;
      });
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() {
        _matches = const [];
        _busy = false;
        _failed = true;
      });
    }
  }

  void _search(String q) {
    _query = q;
    _at = 0;
    if (widget.select.load == null) {
      setState(() => _matches = _filter(q));
      return;
    }
    _timer?.cancel();
    _request++;
    setState(() {
      _busy = true;
      _failed = false;
    });
    _timer = Timer(widget.select.debounce, () => _fetch(_query));
  }

  void _pick(SuOption<T> o) {
    final s = widget.select;
    if (!s.multiple) {
      s.onChanged([o]);
      widget.close();
      return;
    }
    s.onChanged(
      widget.selected.contains(o)
          ? ([...widget.selected]..remove(o))
          : [...widget.selected, o],
    );
    _focus.requestFocus();
  }

  void _move(int by) {
    if (_matches.isEmpty) return;
    setState(() => _at = (_at + by).clamp(0, _matches.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final note = _failed
        ? 'Could not load results'
        : _busy
        ? 'Loading…'
        : _matches.isEmpty
        ? 'No results'
        : null;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _move(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _move(-1),
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SuTextField(
            label: 'Search ${widget.select.label}',
            focusNode: _focus,
            autofocus: true,
            onChanged: _search,
            onSubmitted: (_) {
              if (!_busy && _at < _matches.length) _pick(_matches[_at]);
            },
          ),
          if (note != null)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.all(SuSpace.s4),
                child: Text(note, style: SuType.subtle(c)),
              ),
            ),
          if (!_busy)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < _matches.length; i++) ...[
                      if (_matches[i].group != null &&
                          (i == 0 ||
                              _matches[i - 1].group != _matches[i].group))
                        Semantics(
                          header: true,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              SuSpace.s4,
                              SuSpace.s2,
                              SuSpace.s4,
                              SuSpace.s1,
                            ),
                            child: Text(
                              _matches[i].group!,
                              style: SuType.caption(c),
                            ),
                          ),
                        ),
                      _row(c, i),
                    ],
                  ],
                ),
              ),
            ),
          if (widget.select.multiple)
            SuButton(
              label: 'Done',
              kind: SuButtonKind.ghost,
              onPressed: widget.close,
            ),
        ],
      ),
    );
  }

  Widget _row(SuColors c, int i) {
    final o = _matches[i];
    final on = widget.selected.contains(o);
    return SuPressable(
      label: o.label,
      checked: widget.select.multiple ? on : null,
      selected: widget.select.multiple ? null : on,
      onPressed: () => _pick(o),
      builder: (_, s) => Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: SuSpace.s4),
        decoration: BoxDecoration(
          color: s.hover || i == _at ? c.layerRaised : suClear,
          border: Border(
            left: BorderSide(color: i == _at ? c.accent : suClear, width: 3),
          ),
        ),
        child: Row(
          children: [
            Expanded(child: Text(o.label, style: SuType.body(c))),
            if (on) Icon(LucideIcons.check, size: 18, color: c.text),
          ],
        ),
      ),
    );
  }
}
