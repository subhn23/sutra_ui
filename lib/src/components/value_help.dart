import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../inputs.dart';
import '../overlays.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'data_grid.dart';
import 'pressable.dart';

/// A field for picking one record. Type its code, or search a table of
/// records in a dialog.
///
/// Give [rows] to search on the device, or [search] to ask a server.
class SuValueHelp<R> extends StatefulWidget {
  const SuValueHelp({
    super.key,
    required this.label,
    required this.columns,
    required this.keyOf,
    required this.value,
    required this.onChanged,
    this.rows = const [],
    this.search,
  });

  final String label;
  final List<SuColumn<R>> columns;

  /// The code that identifies a record, shown in the field.
  final String Function(R row) keyOf;
  final R? value;
  final ValueChanged<R?> onChanged;
  final List<R> rows;
  final Future<List<R>> Function(String query)? search;

  /// The records matching [query] in any column.
  Future<List<R>> find(String query) async {
    if (search != null) return search!(query);
    final q = query.toLowerCase();
    return [
      for (final r in rows)
        if (keyOf(r).toLowerCase().contains(q) ||
            columns.any((c) => c.text(r).toLowerCase().contains(q)))
          r,
    ];
  }

  @override
  State<SuValueHelp<R>> createState() => _SuValueHelpState<R>();
}

class _SuValueHelpState<R> extends State<SuValueHelp<R>> {
  late final _text = TextEditingController(text: _code(widget.value));
  final _focus = FocusNode();
  String? _error;
  int _request = 0;

  String _code(R? row) => row == null ? '' : widget.keyOf(row);

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _resolve();
    });
  }

  @override
  void didUpdateWidget(SuValueHelp<R> old) {
    super.didUpdateWidget(old);
    // A rejected code clears the value; keep what was typed and why.
    final rejected = widget.value == null && _error != null;
    if (!rejected && _code(widget.value) != _code(old.value)) {
      _text.text = _code(widget.value);
      _error = null;
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Turns a typed code into its record. Nothing else is accepted.
  Future<void> _resolve() async {
    final typed = _text.text.trim();
    if (typed.toLowerCase() == _code(widget.value).toLowerCase()) return;
    final request = ++_request;
    if (typed.isEmpty) {
      setState(() => _error = null);
      widget.onChanged(null);
      return;
    }
    R? match;
    String? error;
    try {
      for (final r in await widget.find(typed)) {
        if (widget.keyOf(r).toLowerCase() == typed.toLowerCase()) match = r;
      }
      if (match == null) error = 'No ${widget.label} with code $typed';
    } catch (_) {
      error = 'Could not check the code';
    }
    if (!mounted || request != _request) return;
    setState(() => _error = error);
    // A wrong code must not leave the old record selected.
    widget.onChanged(match);
    if (match != null) _text.text = widget.keyOf(match as R);
  }

  Future<void> _open() async {
    final picked = await showSuDialog<R>(
      context,
      builder: (_) => _ValueDialog<R>(help: widget),
    );
    if (!mounted || picked == null) return;
    _request++;
    setState(() => _error = null);
    _text.text = widget.keyOf(picked);
    widget.onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    return SuTextField(
      controller: _text,
      focusNode: _focus,
      label: widget.label,
      errorText: _error,
      // What the code stands for.
      helper: value == null
          ? null
          : widget.columns.map((c) => c.text(value)).join(' · '),
      onSubmitted: (_) => _resolve(),
      trailing: SuIconButton(
        icon: LucideIcons.squareStack,
        semanticLabel: 'Search ${widget.label}',
        onPressed: _open,
      ),
    );
  }
}

class _ValueDialog<R> extends StatefulWidget {
  const _ValueDialog({required this.help});
  final SuValueHelp<R> help;

  @override
  State<_ValueDialog<R>> createState() => _ValueDialogState<R>();
}

class _ValueDialogState<R> extends State<_ValueDialog<R>> {
  static const _limit = 50;
  Timer? _timer;
  List<R> _found = const [];
  String _note = 'Loading…';
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _fetch('');
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetch(String query) async {
    final request = ++_request;
    List<R> found = const [];
    var note = '';
    try {
      found = await widget.help.find(query);
      if (found.isEmpty) note = 'No results';
      if (found.length > _limit) {
        note = 'First $_limit of ${found.length}. Search to narrow.';
      }
    } catch (_) {
      note = 'Could not load results';
    }
    if (!mounted || request != _request) return;
    setState(() {
      _found = found.take(_limit).toList();
      _note = note;
    });
  }

  void _search(String query) {
    _timer?.cancel();
    _request++;
    setState(() => _note = 'Loading…');
    _timer = Timer(
      Duration(milliseconds: widget.help.search == null ? 0 : 250),
      () => _fetch(query),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final columns = widget.help.columns;
    Widget line(List<String> cells, {bool header = false}) => Row(
      children: [
        for (final cell in cells)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(SuSpace.s2),
              child: Text(
                cell,
                style: SuType.subtle(c).copyWith(
                  color: c.text,
                  fontWeight: header ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
      ],
    );
    return SuDialog(
      title: widget.help.label,
      maxWidth: 640,
      actions: [
        SuButton(
          label: 'Cancel',
          kind: SuButtonKind.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SuTextField(label: 'Search', autofocus: true, onChanged: _search),
          if (_note.isNotEmpty)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.all(SuSpace.s2),
                child: Text(_note, style: SuType.subtle(c)),
              ),
            ),
          ColoredBox(
            color: c.layerRaised,
            child: line([for (final col in columns) col.title], header: true),
          ),
          for (final r in _found)
            SuPressable(
              label: [for (final col in columns) col.text(r)].join(', '),
              onPressed: () => Navigator.of(context).pop(r),
              builder: (_, s) => Container(
                constraints: const BoxConstraints(minHeight: 48),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: s.hover ? c.layerRaised : suClear,
                  border: Border(bottom: BorderSide(color: c.border)),
                ),
                child: line([for (final col in columns) col.text(r)]),
              ),
            ),
        ],
      ),
    );
  }
}
