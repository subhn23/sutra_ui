import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../tokens.dart';
import 'pressable.dart';

/// Inline or standalone text link.
class SuLink extends StatelessWidget {
  const SuLink({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return SuPressable(
      label: label,
      button: false,
      link: true,
      onPressed: onPressed,
      builder: (_, s) => Text(
        label,
        style: SuType.body(c).copyWith(
          color: onPressed == null ? c.borderStrong : c.accentText,
          decoration: s.hover ? TextDecoration.underline : TextDecoration.none,
          decorationColor: c.accentText,
        ),
      ),
    );
  }
}

class SuBreadcrumbItem {
  const SuBreadcrumbItem(this.label, {this.onPressed});
  final String label;
  final VoidCallback? onPressed;
}

/// Path to the current page. The last item is the current page.
class SuBreadcrumb extends StatelessWidget {
  const SuBreadcrumb({super.key, required this.items});

  final List<SuBreadcrumbItem> items;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: SuSpace.s2,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i == items.length - 1)
            Semantics(
              selected: true,
              child: Text(items[i].label, style: SuType.body(c)),
            )
          else
            SuLink(label: items[i].label, onPressed: items[i].onPressed),
          if (i < items.length - 1)
            ExcludeSemantics(child: Text('/', style: SuType.subtle(c))),
        ],
      ],
    );
  }
}

/// A bordered row of actions that wraps when space runs out.
class SuToolbar extends StatelessWidget {
  const SuToolbar({super.key, required this.label, required this.children});

  /// Accessible name of the group.
  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: FocusTraversalGroup(
        child: Container(
          padding: const EdgeInsets.all(SuSpace.s1),
          decoration: SuTheme.styleOf(context).panel(c, raised: false),
          child: Wrap(
            spacing: SuSpace.s1,
            runSpacing: SuSpace.s1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Page title bar with optional leading control and actions.
class SuPageHeader extends StatelessWidget {
  const SuPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(
        horizontal: SuSpace.s4,
        vertical: SuSpace.s2,
      ),
      decoration: BoxDecoration(
        color: c.layer,
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: SuSpace.s3)],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: SuTheme.styleOf(context).heading(SuType.heading(c)),
                  ),
                ),
                if (subtitle != null) Text(subtitle!, style: SuType.subtle(c)),
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

class SuTreeNode {
  const SuTreeNode({
    required this.id,
    required this.label,
    this.children = const [],
  });

  final String id;
  final String label;
  final List<SuTreeNode> children;
}

/// Expandable hierarchy. Right arrow opens a branch, left arrow closes it.
class SuTree extends StatefulWidget {
  const SuTree({
    super.key,
    required this.nodes,
    this.selectedId,
    this.onSelected,
    this.initiallyExpanded = const {},
  });

  final List<SuTreeNode> nodes;
  final String? selectedId;
  final ValueChanged<String>? onSelected;
  final Set<String> initiallyExpanded;

  @override
  State<SuTree> createState() => _SuTreeState();
}

class _SuTreeState extends State<SuTree> {
  late final Set<String> _open = {...widget.initiallyExpanded};

  void _set(String id, bool open) =>
      setState(() => open ? _open.add(id) : _open.remove(id));

  List<Widget> _rows(SuColors c, List<SuTreeNode> nodes, int depth) => [
    for (final n in nodes) ...[
      _row(c, n, depth),
      if (_open.contains(n.id)) ..._rows(c, n.children, depth + 1),
    ],
  ];

  Widget _row(SuColors c, SuTreeNode n, int depth) {
    final branch = n.children.isNotEmpty;
    final open = _open.contains(n.id);
    final selected = widget.selectedId == n.id;
    return CallbackShortcuts(
      key: ValueKey(n.id),
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () {
          if (branch) _set(n.id, true);
        },
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
          if (branch) _set(n.id, false);
        },
      },
      child: SuPressable(
        label: n.label,
        selected: selected,
        expanded: branch ? open : null,
        onPressed: () {
          if (branch) _set(n.id, !open);
          widget.onSelected?.call(n.id);
        },
        builder: (_, s) => Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 48),
          color: selected || s.hover ? c.layerRaised : suClear,
          padding: EdgeInsets.only(left: SuSpace.s4 + depth * SuSpace.s5),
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
              Expanded(child: Text(n.label, style: SuType.body(c))),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: _rows(SuTheme.of(context), widget.nodes, 0),
  );
}
