import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../display.dart';
import '../inputs.dart';
import '../tokens.dart';
import 'pressable.dart';

/// A pulsing placeholder for content that is loading. Holds still when the
/// platform asks for reduced motion.
class SuSkeleton extends StatefulWidget {
  const SuSkeleton({super.key, this.width = double.infinity, this.height = 16});

  final double width;
  final double height;

  @override
  State<SuSkeleton> createState() => _SuSkeletonState();
}

class _SuSkeletonState extends State<SuSkeleton>
    with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _anim.stop();
    } else if (!_anim.isAnimating) {
      _anim.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Semantics(
      label: 'Loading',
      child: FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0.5).animate(_anim),
        child: Container(
          width: widget.width,
          height: widget.height,
          color: c.layerRaised,
        ),
      ),
    );
  }
}

/// A row of avatars with a count of the ones that do not fit.
class SuAvatarGroup extends StatelessWidget {
  const SuAvatarGroup({super.key, required this.names, this.max = 4});

  final List<String> names;
  final int max;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final shown = names.take(max).toList();
    final rest = names.length - shown.length;
    return Semantics(
      label: names.join(', '),
      excludeSemantics: true,
      child: Wrap(
        spacing: 2,
        runSpacing: 2,
        children: [
          for (final n in shown) SuAvatar(name: n),
          if (rest > 0)
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: c.borderStrong),
              ),
              child: Text(
                '+$rest',
                textScaler: TextScaler.noScaling,
                style: SuType.subtle(c),
              ),
            ),
        ],
      ),
    );
  }
}

/// An avatar with a name and a line of detail.
class SuPersona extends StatelessWidget {
  const SuPersona({super.key, required this.name, this.detail});

  final String name;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(child: SuAvatar(name: name)),
          const SizedBox(width: SuSpace.s3),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: SuType.body(c)),
                if (detail != null) Text(detail!, style: SuType.subtle(c)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// An image with a loading placeholder and an error state.
class SuImage extends StatelessWidget {
  const SuImage({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final ImageProvider image;
  final String semanticLabel;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Semantics(
      image: true,
      label: semanticLabel,
      child: Image(
        image: image,
        width: width,
        height: height,
        fit: fit,
        excludeFromSemantics: true,
        frameBuilder: (_, child, frame, sync) => sync || frame != null
            ? child
            : SuSkeleton(width: width ?? 120, height: height ?? 80),
        errorBuilder: (_, _, _) => Container(
          width: width ?? 120,
          height: height ?? 80,
          color: c.layerRaised,
          alignment: Alignment.center,
          child: Icon(LucideIcons.imageOff, color: c.textSubtle),
        ),
      ),
    );
  }
}

/// One slide at a time, with buttons, swiping and arrow keys. Never
/// advances on its own.
class SuCarousel extends StatefulWidget {
  const SuCarousel({super.key, required this.items, this.height = 200});

  final List<Widget> items;
  final double height;

  @override
  State<SuCarousel> createState() => _SuCarouselState();
}

class _SuCarouselState extends State<SuCarousel> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int i) {
    if (i < 0 || i >= widget.items.length) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(i);
    } else {
      _pages.animateToPage(
        i,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _go(_index - 1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _go(_index + 1),
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: widget.height,
            child: PageView(
              controller: _pages,
              onPageChanged: (i) => setState(() => _index = i),
              children: widget.items,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SuIconButton(
                icon: LucideIcons.chevronLeft,
                semanticLabel: 'Previous slide',
                onPressed: _index > 0 ? () => _go(_index - 1) : null,
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  '${_index + 1} / ${widget.items.length}',
                  style: SuType.code(c),
                ),
              ),
              SuIconButton(
                icon: LucideIcons.chevronRight,
                semanticLabel: 'Next slide',
                onPressed: _index < widget.items.length - 1
                    ? () => _go(_index + 1)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SuStep {
  const SuStep({required this.title, required this.content});
  final String title;
  final Widget content;
}

/// A vertical, numbered sequence of steps with the current one open.
class SuStepper extends StatelessWidget {
  const SuStepper({
    super.key,
    required this.steps,
    required this.current,
    required this.onStep,
  });

  final List<SuStep> steps;
  final int current;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          SuPressable(
            label:
                'Step ${i + 1} of ${steps.length}: ${steps[i].title}'
                '${i < current ? ', done' : ''}',
            selected: i == current,
            onPressed: () => onStep(i),
            builder: (_, s) => Container(
              width: double.infinity,
              color: s.hover ? c.layerRaised : suClear,
              padding: const EdgeInsets.symmetric(vertical: SuSpace.s2),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == current ? c.accent : suClear,
                      border: Border.all(
                        color: i == current ? c.accent : c.borderStrong,
                      ),
                    ),
                    child: i < current
                        ? Icon(LucideIcons.check, size: 16, color: c.text)
                        : Text(
                            '${i + 1}',
                            textScaler: TextScaler.noScaling,
                            style: SuType.subtle(c).copyWith(
                              color: i == current ? c.onAccent : c.text,
                            ),
                          ),
                  ),
                  const SizedBox(width: SuSpace.s3),
                  Expanded(child: Text(steps[i].title, style: SuType.body(c))),
                ],
              ),
            ),
          ),
          if (i == current)
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 0, 0, SuSpace.s4),
              child: steps[i].content,
            ),
        ],
      ],
    );
  }
}

/// A list the user reorders by dragging a handle or with assistive actions.
class SuReorderableList extends StatelessWidget {
  const SuReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
  });

  /// Labels, which must be unique.
  final List<String> items;

  /// Receives the list in its new order.
  final ValueChanged<List<String>> onReorder;

  void _move(int from, int to) {
    final next = [...items];
    next.insert(to, next.removeAt(from));
    onReorder(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return ReorderableList(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      onReorderItem: _move,
      itemBuilder: (context, i) => Semantics(
        key: ValueKey(items[i]),
        container: true,
        label: items[i],
        excludeSemantics: true,
        customSemanticsActions: {
          if (i > 0)
            const CustomSemanticsAction(label: 'Move up'): () =>
                _move(i, i - 1),
          if (i < items.length - 1)
            const CustomSemanticsAction(label: 'Move down'): () =>
                _move(i, i + 1),
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          decoration: BoxDecoration(
            color: c.layer,
            border: Border(bottom: BorderSide(color: c.border)),
          ),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: i,
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(
                      LucideIcons.gripVertical,
                      size: 18,
                      color: c.textSubtle,
                    ),
                  ),
                ),
              ),
              Expanded(child: Text(items[i], style: SuType.body(c))),
            ],
          ),
        ),
      ),
    );
  }
}

/// A square scrollbar.
class SuScrollbar extends StatelessWidget {
  const SuScrollbar({
    super.key,
    required this.child,
    this.controller,
    this.thumbVisibility = false,
  });

  final Widget child;
  final ScrollController? controller;
  final bool thumbVisibility;

  @override
  Widget build(BuildContext context) => RawScrollbar(
    controller: controller,
    thumbVisibility: thumbVisibility,
    thickness: 8,
    radius: Radius.zero,
    thumbColor: SuTheme.of(context).borderStrong,
    child: child,
  );
}

/// Pull down at the top of a scroll view to reload. Assistive technology
/// gets a Refresh action.
class SuRefresh extends StatefulWidget {
  const SuRefresh({super.key, required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  State<SuRefresh> createState() => _SuRefreshState();
}

class _SuRefreshState extends State<SuRefresh> {
  static const _trigger = 80.0;
  double _pulled = 0;
  bool _busy = false;

  Future<void> _refresh() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    if (n is OverscrollNotification &&
        n.overscroll < 0 &&
        n.dragDetails != null) {
      _pulled -= n.overscroll;
    } else if (n is ScrollUpdateNotification && n.dragDetails != null) {
      // Bouncing physics scrolls past the edge instead of reporting overscroll.
      final past = n.metrics.minScrollExtent - n.metrics.pixels;
      if (past > _pulled) _pulled = past;
    } else if (n is ScrollEndNotification) {
      if (_pulled >= _trigger) _refresh();
      _pulled = 0;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    customSemanticsActions: {
      const CustomSemanticsAction(label: 'Refresh'): () => _refresh(),
    },
    child: Column(
      children: [
        if (_busy) const SuProgressBar(label: 'Refreshing'),
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: widget.child,
          ),
        ),
      ],
    ),
  );
}

/// A [SuDataTable] split into pages.
class SuPaginatedTable extends StatefulWidget {
  const SuPaginatedTable({
    super.key,
    required this.columns,
    required this.rows,
    this.pageSize = 10,
  }) : assert(pageSize > 0);

  final List<String> columns;
  final List<List<String>> rows;
  final int pageSize;

  @override
  State<SuPaginatedTable> createState() => _SuPaginatedTableState();
}

class _SuPaginatedTableState extends State<SuPaginatedTable> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final total = widget.rows.length;
    final last = total == 0 ? 0 : (total - 1) ~/ widget.pageSize;
    final page = _page.clamp(0, last);
    final from = page * widget.pageSize;
    final to = (from + widget.pageSize).clamp(0, total);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SuDataTable(
          columns: widget.columns,
          rows: widget.rows.sublist(from, to),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  total == 0 ? '0 rows' : '${from + 1}-$to of $total',
                  style: SuType.subtle(c),
                ),
              ),
            ),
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
        ),
      ],
    );
  }
}
