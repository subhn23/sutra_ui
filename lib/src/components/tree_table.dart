import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../tokens.dart';
import 'data_grid.dart';
import 'pressable.dart';

/// A row of a [SuTreeTable] and the rows under it.
class SuTreeRow<R> {
  const SuTreeRow(this.value, {this.children = const []});

  final R value;
  final List<SuTreeRow<R>> children;
}

/// A table of nested rows. The first column shows the hierarchy. Sorting
/// reorders rows among their siblings, so children stay with their parent.
///
/// Right arrow opens the focused row, left arrow closes it.
class SuTreeTable<R> extends StatefulWidget {
  const SuTreeTable({
    super.key,
    required this.columns,
    required this.rows,
    this.initiallyExpanded = const {},
    this.selected,
    this.onSelected,
  });

  /// [SuColumn.pinned] is not used here.
  final List<SuColumn<R>> columns;
  final List<SuTreeRow<R>> rows;
  final Set<R> initiallyExpanded;
  final R? selected;
  final ValueChanged<R>? onSelected;

  @override
  State<SuTreeTable<R>> createState() => _SuTreeTableState<R>();
}

class _SuTreeTableState<R> extends State<SuTreeTable<R>> {
  late final Set<R> _open = {...widget.initiallyExpanded};
  int? _sort;
  bool _descending = false;

  void _set(R value, bool open) =>
      setState(() => open ? _open.add(value) : _open.remove(value));

  void _sortOn(int i) => setState(() {
    if (_sort != i) {
      _sort = i;
      _descending = false;
    } else if (!_descending) {
      _descending = true;
    } else {
      _sort = null;
    }
  });

  /// The rows on show, with their depth.
  List<(SuTreeRow<R>, int)> _flatten(List<SuTreeRow<R>> rows, int depth) {
    final by = _sort == null ? null : widget.columns[_sort!].sortBy;
    final ordered = [...rows];
    if (by != null) {
      ordered.sort(
        (a, b) => (_descending ? -1 : 1) * by(a.value).compareTo(by(b.value)),
      );
    }
    return [
      for (final r in ordered) ...[
        (r, depth),
        if (_open.contains(r.value)) ..._flatten(r.children, depth + 1),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final height = MediaQuery.textScalerOf(context).scale(16) * 1.5 + 24;
    return LayoutBuilder(
      builder: (context, box) {
        // The first column takes any width the others leave over.
        final used = widget.columns.fold(0.0, (w, col) => w + col.width);
        final extra = (box.maxWidth - used).clamp(0.0, double.infinity);
        double width(int i) => widget.columns[i].width + (i == 0 ? extra : 0);

        Widget line(List<Widget> cells, Color? color) => Container(
          height: height + 1,
          decoration: BoxDecoration(
            color: color,
            border: Border(bottom: BorderSide(color: c.border)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: cells),
        );

        Widget align(int i, Widget child) => Container(
          width: width(i),
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: SuSpace.s3),
          alignment: widget.columns[i].numeric
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: child,
        );

        Widget text(String s, {bool strong = false}) => Text(
          s,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SuType.subtle(c).copyWith(
            color: c.text,
            fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
          ),
        );

        Widget header(int i) {
          final col = widget.columns[i];
          if (col.sortBy == null) {
            return align(i, text(col.title, strong: true));
          }
          final sorted = _sort == i;
          return SuPressable(
            label: sorted
                ? '${col.title}, sorted '
                      '${_descending ? 'descending' : 'ascending'}'
                : 'Sort by ${col.title}',
            onPressed: () => _sortOn(i),
            builder: (_, _) => align(
              i,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: text(col.title, strong: true)),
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

        Widget row(SuTreeRow<R> r, int depth) {
          final branch = r.children.isNotEmpty;
          final open = _open.contains(r.value);
          final first = widget.columns.first;
          final on = widget.selected == r.value;
          return CallbackShortcuts(
            key: ValueKey(r.value),
            bindings: {
              const SingleActivator(LogicalKeyboardKey.arrowRight): () {
                if (branch) _set(r.value, true);
              },
              const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
                if (branch) _set(r.value, false);
              },
            },
            child: line([
              SizedBox(
                width: width(0),
                height: height,
                child: SuPressable(
                  label: '${first.text(r.value)}, level ${depth + 1}',
                  expanded: branch ? open : null,
                  selected: on,
                  onPressed: () {
                    if (branch) _set(r.value, !open);
                    widget.onSelected?.call(r.value);
                  },
                  builder: (_, _) => Padding(
                    padding: EdgeInsets.only(
                      left: SuSpace.s2 + depth * SuSpace.s4,
                      right: SuSpace.s2,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: SuSpace.s5,
                          child: branch
                              ? Icon(
                                  open
                                      ? LucideIcons.chevronDown
                                      : LucideIcons.chevronRight,
                                  size: 16,
                                  color: c.textSubtle,
                                )
                              : null,
                        ),
                        Expanded(child: text(first.text(r.value))),
                      ],
                    ),
                  ),
                ),
              ),
              for (var i = 1; i < widget.columns.length; i++)
                align(
                  i,
                  widget.columns[i].cell?.call(context, r.value) ??
                      text(widget.columns[i].text(r.value)),
                ),
            ], on ? c.layerRaised : null),
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              line([
                for (var i = 0; i < widget.columns.length; i++) header(i),
              ], c.layerRaised),
              for (final (r, depth) in _flatten(widget.rows, 0)) row(r, depth),
            ],
          ),
        );
      },
    );
  }
}
