import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../inputs.dart';
import '../tokens.dart';
import 'forms.dart';
import 'pressable.dart';

/// A column of a [SuDataGrid] showing rows of type [R].
class SuColumn<R> {
  const SuColumn({
    required this.title,
    required this.text,
    this.sortBy,
    this.cell,
    this.width = 160,
    this.pinned = false,
    this.numeric = false,
  });

  final String title;

  /// The cell as text. Also what the filter searches.
  final String Function(R row) text;

  /// Makes the column sortable.
  final Comparable<Object?> Function(R row)? sortBy;

  /// Draws the cell instead of [text].
  final Widget Function(BuildContext context, R row)? cell;

  final double width;

  /// Stays in place while the other columns scroll sideways.
  final bool pinned;

  /// Aligns to the end.
  final bool numeric;
}

/// A table with sorting, filtering, row selection, pinned columns, custom
/// cells and paging.
class SuDataGrid<R> extends StatefulWidget {
  const SuDataGrid({
    super.key,
    required this.columns,
    required this.rows,
    this.selected,
    this.onSelected,
    this.filterable = false,
    this.pageSize,
  }) : assert(pageSize == null || pageSize > 0);

  final List<SuColumn<R>> columns;
  final List<R> rows;

  /// Selected rows. Give [onSelected] to show checkboxes.
  final Set<R>? selected;
  final ValueChanged<Set<R>>? onSelected;

  final bool filterable;
  final int? pageSize;

  @override
  State<SuDataGrid<R>> createState() => _SuDataGridState<R>();
}

class _SuDataGridState<R> extends State<SuDataGrid<R>> {
  int? _sort;
  bool _descending = false;
  String _filter = '';
  int _page = 0;

  List<R> _visible() {
    final q = _filter.toLowerCase();
    final rows = [
      for (final r in widget.rows)
        if (q.isEmpty ||
            widget.columns.any((c) => c.text(r).toLowerCase().contains(q)))
          r,
    ];
    final by = _sort == null ? null : widget.columns[_sort!].sortBy;
    if (by != null) {
      rows.sort((a, b) => (_descending ? -1 : 1) * by(a).compareTo(by(b)));
    }
    return rows;
  }

  // Ascending, then descending, then the original order.
  void _sortOn(int i) => setState(() {
    if (_sort != i) {
      _sort = i;
      _descending = false;
    } else if (!_descending) {
      _descending = true;
    } else {
      _sort = null;
    }
    _page = 0;
  });

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final rows = _visible();
    final size = widget.pageSize ?? (rows.isEmpty ? 1 : rows.length);
    final last = rows.isEmpty ? 0 : (rows.length - 1) ~/ size;
    final page = _page.clamp(0, last);
    final shown = rows.skip(page * size).take(size).toList();
    // Rows of the pinned and scrolling halves must line up, so each has one
    // fixed height that grows with the text size.
    final height = MediaQuery.textScalerOf(context).scale(16) * 1.5 + 24;
    final selected = widget.selected ?? <R>{};
    final selectable = widget.onSelected != null;

    Widget box(bool on, String label, VoidCallback onPressed) => SizedBox(
      width: 48,
      height: height,
      child: SuPressable(
        label: label,
        checked: on,
        onPressed: onPressed,
        builder: (_, _) => Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: on ? c.accent : suClear,
            border: Border.all(color: on ? c.accent : c.borderStrong, width: 2),
            borderRadius: SuTheme.styleOf(context)
                .corners(SuTheme.styleOf(context).checkRadius),
          ),
          child: on
              ? Icon(LucideIcons.check, size: 16, color: c.onAccent)
              : null,
        ),
      ),
    );

    // One more than the cells, so that the border does not shrink them.
    Widget line(Widget child, {Color? color}) => Container(
      height: height + 1,
      decoration: BoxDecoration(
        color: color,
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: child,
    );

    // The last scrolling column takes any width the others leave over.
    var stretched = -1;
    var extra = 0.0;
    double widthOf(SuColumn<R> col) =>
        col.width +
        (stretched >= 0 && identical(col, widget.columns[stretched])
            ? extra
            : 0);

    Widget align(SuColumn<R> col, Widget child) => Container(
      width: widthOf(col),
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: SuSpace.s3),
      alignment: col.numeric ? Alignment.centerRight : Alignment.centerLeft,
      child: child,
    );

    Widget header(int i) {
      final col = widget.columns[i];
      final sorted = _sort == i;
      final title = Text(
        col.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: SuType.subtle(c)
            .copyWith(color: c.text, fontWeight: FontWeight.w600),
      );
      if (col.sortBy == null) return align(col, title);
      return SuPressable(
        label: sorted
            ? '${col.title}, sorted ${_descending ? 'descending' : 'ascending'}'
            : 'Sort by ${col.title}',
        onPressed: () => _sortOn(i),
        builder: (_, _) => align(
          col,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: title),
              const SizedBox(width: SuSpace.s1),
              Icon(
                !sorted
                    ? LucideIcons.arrowUpDown
                    : _descending
                    ? LucideIcons.arrowDown
                    : LucideIcons.arrowUp,
                size: 14,
                color: sorted ? c.accentText : c.textSubtle,
              ),
            ],
          ),
        ),
      );
    }

    Widget cell(SuColumn<R> col, R row) => align(
      col,
      col.cell?.call(context, row) ??
          Text(
            col.text(row),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SuType.subtle(c).copyWith(color: c.text),
          ),
    );

    Color? fill(R r) => selected.contains(r) ? c.layerRaised : null;

    Widget half(List<int> cols, {required bool boxes}) {
      final allOn = shown.isNotEmpty && shown.every(selected.contains);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          line(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (boxes)
                  box(
                    allOn,
                    'Select all rows on this page',
                    () => widget.onSelected!(
                      allOn
                          ? selected.difference(shown.toSet())
                          : {...selected, ...shown},
                    ),
                  ),
                for (final i in cols) header(i),
              ],
            ),
            color: c.layerRaised,
          ),
          for (final r in shown)
            line(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (boxes)
                    box(
                      selected.contains(r),
                      'Select ${widget.columns.first.text(r)}',
                      () => widget.onSelected!(
                        selected.contains(r)
                            ? ({...selected}..remove(r))
                            : {...selected, r},
                      ),
                    ),
                  for (final i in cols) cell(widget.columns[i], r),
                ],
              ),
              color: fill(r),
            ),
        ],
      );
    }

    final pinned = [
      for (var i = 0; i < widget.columns.length; i++)
        if (widget.columns[i].pinned) i,
    ];
    final free = [
      for (var i = 0; i < widget.columns.length; i++)
        if (!widget.columns[i].pinned) i,
    ];
    final pinnedWidth =
        (selectable ? 48.0 : 0) +
        pinned.fold(0.0, (w, i) => w + widget.columns[i].width);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.filterable)
          SuSearchField(
            label: 'Filter rows',
            onChanged: (v) => setState(() {
              _filter = v;
              _page = 0;
            }),
          ),
        LayoutBuilder(
          builder: (context, constraints) {
            // Pinning is dropped when it would leave no room to scroll.
            final pin = pinnedWidth < constraints.maxWidth - 96;
            final scrolled = pin ? free : [...pinned, ...free];
            final used =
                (selectable ? 48.0 : 0) +
                widget.columns.fold(0.0, (w, col) => w + col.width);
            stretched = scrolled.isEmpty ? -1 : scrolled.last;
            extra = (constraints.maxWidth - used).clamp(0.0, double.infinity);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (pin && (selectable || pinned.isNotEmpty))
                  half(pinned, boxes: selectable),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: half(scrolled, boxes: selectable && !pin),
                  ),
                ),
              ],
            );
          },
        ),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.all(SuSpace.s4),
            child: Text('No matching rows', style: SuType.subtle(c)),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  [
                    if (selected.isNotEmpty) '${selected.length} selected',
                    '${rows.length} rows',
                    if (widget.pageSize != null)
                      'page ${page + 1} of ${last + 1}',
                  ].join(' · '),
                  style: SuType.subtle(c),
                ),
              ),
            ),
            if (widget.pageSize != null) ...[
              SuIconButton(
                icon: LucideIcons.chevronLeft,
                semanticLabel: 'Previous page',
                onPressed: page > 0
                    ? () => setState(() => _page = page - 1)
                    : null,
              ),
              SuIconButton(
                icon: LucideIcons.chevronRight,
                semanticLabel: 'Next page',
                onPressed: page < last
                    ? () => setState(() => _page = page + 1)
                    : null,
              ),
            ],
          ],
        ),
      ],
    );
  }
}
