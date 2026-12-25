import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../inputs.dart';
import '../overlays.dart';
import '../tokens.dart';
import '../widgets.dart';

/// A field that can be sorted, grouped or filtered by.
class SuViewField {
  const SuViewField(this.key, this.label, {this.values = const []});

  final String key;
  final String label;

  /// The values offered as filters.
  final List<String> values;
}

/// How a list is sorted, grouped and filtered.
@immutable
class SuViewSettings {
  const SuViewSettings({
    this.sortBy,
    this.descending = false,
    this.groupBy,
    this.filters = const {},
  });

  final String? sortBy;
  final bool descending;
  final String? groupBy;

  /// For each field, the values to keep. An empty set keeps everything.
  final Map<String, Set<String>> filters;

  int get filterCount => filters.values.fold(0, (n, v) => n + v.length);

  /// Filters, sorts and groups [rows]. Without [groupBy] there is one group
  /// with an empty name.
  Map<String, List<R>> apply<R>(
    Iterable<R> rows,
    Comparable<Object?> Function(R row, String key) field,
  ) {
    final kept = [
      for (final r in rows)
        if (filters.entries.every(
          (f) => f.value.isEmpty || f.value.contains('${field(r, f.key)}'),
        ))
          r,
    ];
    if (sortBy != null) {
      kept.sort(
        (a, b) =>
            (descending ? -1 : 1) *
            field(a, sortBy!).compareTo(field(b, sortBy!)),
      );
    }
    final groups = <String, List<R>>{};
    for (final r in kept) {
      final name = groupBy == null ? '' : '${field(r, groupBy!)}';
      groups.putIfAbsent(name, () => []).add(r);
    }
    return groups;
  }

  @override
  bool operator ==(Object other) =>
      other is SuViewSettings &&
      other.sortBy == sortBy &&
      other.descending == descending &&
      other.groupBy == groupBy &&
      other.filters.length == filters.length &&
      filters.entries.every((e) => setEquals(e.value, other.filters[e.key]));

  @override
  int get hashCode =>
      Object.hash(sortBy, descending, groupBy, Object.hashAll(filters.keys));
}

/// Opens the sort, group and filter dialog. Returns null if cancelled.
Future<SuViewSettings?> showSuViewSettings(
  BuildContext context, {
  required SuViewSettings value,
  List<SuViewField> sorts = const [],
  List<SuViewField> groups = const [],
  List<SuViewField> filters = const [],
}) => showSuDialog<SuViewSettings>(
  context,
  builder: (_) => SuViewSettingsDialog(
    value: value,
    sorts: sorts,
    groups: groups,
    filters: filters,
  ),
);

/// The dialog shown by [showSuViewSettings].
class SuViewSettingsDialog extends StatefulWidget {
  const SuViewSettingsDialog({
    super.key,
    required this.value,
    this.sorts = const [],
    this.groups = const [],
    this.filters = const [],
  });

  final SuViewSettings value;
  final List<SuViewField> sorts;
  final List<SuViewField> groups;
  final List<SuViewField> filters;

  @override
  State<SuViewSettingsDialog> createState() => _SuViewSettingsDialogState();
}

class _SuViewSettingsDialogState extends State<SuViewSettingsDialog> {
  late String _sort = widget.value.sortBy ?? '';
  late bool _descending = widget.value.descending;
  late String _group = widget.value.groupBy ?? '';
  late final Map<String, Set<String>> _filters = {
    for (final e in widget.value.filters.entries) e.key: {...e.value},
  };

  SuViewSettings get _result => SuViewSettings(
    sortBy: _sort.isEmpty ? null : _sort,
    descending: _descending,
    groupBy: _group.isEmpty ? null : _group,
    filters: {
      for (final e in _filters.entries)
        if (e.value.isNotEmpty) e.key: e.value,
    },
  );

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    Widget heading(String text) => Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(top: SuSpace.s3, bottom: SuSpace.s1),
        child: Text(
          text,
          style: SuTheme.styleOf(context).heading(SuType.heading(c)),
        ),
      ),
    );
    return SuDialog(
      title: 'View settings',
      actions: [
        SuButton(
          label: 'Reset',
          kind: SuButtonKind.ghost,
          onPressed: () => setState(() {
            _sort = '';
            _group = '';
            _descending = false;
            _filters.clear();
          }),
        ),
        SuButton(
          label: 'Cancel',
          kind: SuButtonKind.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        SuButton(
          label: 'Apply',
          onPressed: () => Navigator.of(context).pop(_result),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.sorts.isNotEmpty) ...[
            heading('Sort by'),
            SuRadioGroup<String>(
              options: {
                '': 'Original order',
                for (final f in widget.sorts) f.key: f.label,
              },
              value: _sort,
              onChanged: (v) => setState(() => _sort = v),
            ),
            SuCheckbox(
              label: 'Descending',
              value: _descending,
              onChanged: _sort.isEmpty
                  ? null
                  : (v) => setState(() => _descending = v),
            ),
          ],
          if (widget.groups.isNotEmpty) ...[
            heading('Group by'),
            SuRadioGroup<String>(
              options: {
                '': 'No grouping',
                for (final f in widget.groups) f.key: f.label,
              },
              value: _group,
              onChanged: (v) => setState(() => _group = v),
            ),
          ],
          for (final f in widget.filters) ...[
            heading('Filter by ${f.label}'),
            for (final v in f.values)
              SuCheckbox(
                label: v,
                value: _filters[f.key]?.contains(v) ?? false,
                onChanged: (on) => setState(() {
                  final set = _filters.putIfAbsent(f.key, () => {});
                  on ? set.add(v) : set.remove(v);
                }),
              ),
          ],
        ],
      ),
    );
  }
}
