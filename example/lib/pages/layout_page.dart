import 'package:flutter/widgets.dart';
import 'package:sutra_ui/sutra_ui.dart';

class LayoutPage extends StatefulWidget {
  const LayoutPage({super.key});

  @override
  State<LayoutPage> createState() => _LayoutPageState();
}

class _LayoutPageState extends State<LayoutPage> {
  static const _count = 8;
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final size = WindowSize.of(context);
    final single = !size.isAtLeast(WindowSize.expanded);

    final list = ListView(
      padding: const EdgeInsets.all(SuSpace.s3),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            SuSpace.s2,
            SuSpace.s2,
            SuSpace.s2,
            SuSpace.s3,
          ),
          child: Text('Layout', style: SuType.title(c)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            SuSpace.s2,
            0,
            SuSpace.s2,
            SuSpace.s4,
          ),
          child: Text(
            'Resize the window or rotate the device. Navigation switches '
            'between bottom bar, rail and sidebar. This list/detail uses '
            'SuTwoPane: one pane on small windows, two on wide ones.',
            style: SuType.subtle(c),
          ),
        ),
        for (var i = 0; i < _count; i++)
          _Row(
            key: Key('item-$i'),
            label: 'Item ${i + 1}',
            selected: _selected == i,
            onTap: () => setState(() => _selected = i),
          ),
      ],
    );

    final detail = _selected == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.all(SuSpace.s5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (single) ...[
                  SuButton(
                    key: const Key('back'),
                    label: 'Back',
                    icon: LucideIcons.arrowLeft,
                    kind: SuButtonKind.ghost,
                    onPressed: () => setState(() => _selected = null),
                  ),
                  const SizedBox(height: SuSpace.s3),
                ],
                Text(
                  'Detail for Item ${_selected! + 1}',
                  style: SuType.title(c),
                ),
                const SizedBox(height: SuSpace.s3),
                Text(
                  'On compact and medium windows this replaces the list. On '
                  'wide windows it sits beside it.',
                  style: SuType.body(c),
                ),
                const SizedBox(height: SuSpace.s4),
                const SuCard(
                  child: SuMeter(
                    segments: 4,
                    filled: 3,
                    color: Color(0xFF198038),
                  ),
                ),
              ],
            ),
          );

    return SuTwoPane(
      list: list,
      detail: detail,
      showDetail: _selected != null,
      emptyDetail: Center(
        child: Text('Select an item', style: SuType.subtle(c)),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: const EdgeInsets.symmetric(
              horizontal: SuSpace.s3,
              vertical: SuSpace.s3,
            ),
            decoration: BoxDecoration(
              color: selected ? c.layerRaised : const Color(0x00000000),
              border: Border(
                left: BorderSide(
                  color: selected ? c.accent : const Color(0x00000000),
                  width: 3,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(child: Text(label, style: SuType.body(c))),
                Icon(LucideIcons.chevronRight, size: 18, color: c.textSubtle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
