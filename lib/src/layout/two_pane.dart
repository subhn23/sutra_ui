import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'window_size.dart';

/// List/detail layout.
///
/// * expanded: both panes side by side. The list has a fixed width and the
///   detail shows [emptyDetail] until something is selected.
/// * otherwise: one pane at a time, the detail replacing the list while
///   [showDetail] is true. The caller owns the selection and back handling.
class SuTwoPane extends StatelessWidget {
  const SuTwoPane({
    super.key,
    required this.list,
    required this.detail,
    required this.showDetail,
    this.emptyDetail,
    this.listWidth = 340,
  });

  final Widget list;
  final Widget detail;
  final bool showDetail;
  final Widget? emptyDetail;
  final double listWidth;

  @override
  Widget build(BuildContext context) {
    if (!WindowSize.of(context).isAtLeast(WindowSize.expanded)) {
      return showDetail ? detail : list;
    }
    final c = SuTheme.of(context);
    return Row(
      children: [
        Container(
          key: const Key('su-pane-list'),
          width: listWidth,
          decoration: BoxDecoration(
            border: Border(right: BorderSide(color: c.border)),
          ),
          child: list,
        ),
        Expanded(
          child: showDetail ? detail : (emptyDetail ?? const SizedBox.expand()),
        ),
      ],
    );
  }
}
