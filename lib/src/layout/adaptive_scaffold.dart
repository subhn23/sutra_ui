import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'window_size.dart';

class SuDestination {
  const SuDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
  });

  final String label;
  final IconData icon;

  /// Defaults to [icon], which is tinted with the accent colour when selected.
  final IconData? selectedIcon;
}

/// App frame that adapts its navigation to the window size:
///
/// * compact:  bottom tab bar
/// * medium:   narrow icon rail with labels
/// * expanded: full sidebar with an optional [sidebarHeader]
class SuAdaptiveScaffold extends StatelessWidget {
  const SuAdaptiveScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.body,
    this.sidebarHeader,
  }) : assert(destinations.length >= 2);

  final List<SuDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget body;
  final Widget? sidebarHeader;

  @override
  Widget build(BuildContext context) {
    final size = WindowSize.of(context);
    // There is no Material Scaffold to make room for the on-screen keyboard,
    // so the body is padded by it; on phones the bottom bar steps aside.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final content = Expanded(
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: SafeArea(child: body),
      ),
    );
    final nav = _Nav(
      size: size,
      destinations: destinations,
      selectedIndex: selectedIndex,
      onSelected: onSelected,
      header: sidebarHeader,
    );
    return size == WindowSize.compact
        ? Column(children: [content, if (keyboard == 0) nav])
        : Row(children: [nav, content]);
  }
}

class _Nav extends StatelessWidget {
  const _Nav({
    required this.size,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.header,
  });

  final WindowSize size;
  final List<SuDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final pad = MediaQuery.paddingOf(context);
    final items = [
      for (var i = 0; i < destinations.length; i++)
        _NavItem(
          dest: destinations[i],
          selected: i == selectedIndex,
          size: size,
          onTap: () => onSelected(i),
        ),
    ];
    final (key, width) = switch (size) {
      WindowSize.compact => ('su-nav-bottom', null),
      WindowSize.medium => ('su-nav-rail', 104.0),
      WindowSize.expanded => ('su-nav-sidebar', 240.0),
    };
    final vertical = size != WindowSize.compact;
    return Container(
      key: Key(key),
      width: width,
      padding: vertical
          ? EdgeInsets.only(top: pad.top, bottom: pad.bottom)
          : EdgeInsets.only(bottom: pad.bottom),
      decoration: BoxDecoration(
        color: c.layer,
        border: Border(
          right: vertical ? BorderSide(color: c.border) : BorderSide.none,
          top: vertical ? BorderSide.none : BorderSide(color: c.border),
        ),
      ),
      child: vertical
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (size == WindowSize.expanded && header != null)
                  Container(
                    padding: const EdgeInsets.all(SuSpace.s4),
                    margin: const EdgeInsets.only(bottom: SuSpace.s2),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.border)),
                    ),
                    child: header,
                  )
                else
                  const SizedBox(height: SuSpace.s2),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: items,
                    ),
                  ),
                ),
              ],
            )
          : items.length <= 5
          ? Row(children: [for (final i in items) Expanded(child: i)])
          // Too many for equal slots: fixed-width items that scroll.
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final i in items) SizedBox(width: 88, child: i),
                ],
              ),
            ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.dest,
    required this.selected,
    required this.size,
    required this.onTap,
  });

  final SuDestination dest;
  final bool selected;
  final WindowSize size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final sidebar = size == WindowSize.expanded;
    final compact = size == WindowSize.compact;
    final icon = Icon(
      selected ? (dest.selectedIcon ?? dest.icon) : dest.icon,
      color: selected ? c.accentText : c.textSubtle,
      size: 20,
    );
    final label = Text(
      dest.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: SuType.body(c).copyWith(
        color: selected ? c.text : c.textSubtle,
        fontSize: sidebar ? 14 : 11,
        height: 1.2,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
    );
    // A bar marks the selected destination: on the leading edge in the
    // sidebar and rail, on the top edge in the bottom bar.
    final indicator = selected
        ? Positioned(
            top: 0,
            bottom: compact ? null : 0,
            left: 0,
            right: compact ? 0 : null,
            child: Container(
              key: const Key('su-nav-indicator'),
              width: compact ? null : 3,
              height: compact ? 3 : null,
              color: c.accent,
            ),
          )
        : null;
    return Semantics(
      button: true,
      selected: selected,
      label: dest.label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Stack(
            children: [
              Container(
                constraints: BoxConstraints(minHeight: sidebar ? 48 : 56),
                padding: EdgeInsets.symmetric(
                  horizontal: sidebar ? SuSpace.s4 : SuSpace.s1,
                  vertical: sidebar ? SuSpace.s3 : SuSpace.s2,
                ),
                color: selected && !compact ? c.layerRaised : null,
                alignment: sidebar ? Alignment.centerLeft : Alignment.center,
                child: sidebar
                    ? Row(
                        children: [
                          icon,
                          const SizedBox(width: SuSpace.s4),
                          Flexible(child: label),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [icon, const SizedBox(height: 4), label],
                      ),
              ),
              ?indicator,
            ],
          ),
        ),
      ),
    );
  }
}
