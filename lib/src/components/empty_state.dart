import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../tokens.dart';

/// Why there is nothing to show.
enum SuEmptyKind { noData, noResults, error, success }

/// An icon, a title, an explanation and what to do next.
class SuEmptyState extends StatelessWidget {
  const SuEmptyState({
    super.key,
    required this.title,
    this.message,
    this.kind = SuEmptyKind.noData,
    this.icon,
    this.actions = const [],
  });

  final String title;
  final String? message;
  final SuEmptyKind kind;

  /// Replaces the icon that goes with [kind].
  final IconData? icon;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final (glyph, colour) = switch (kind) {
      SuEmptyKind.noData => (LucideIcons.inbox, c.textSubtle),
      SuEmptyKind.noResults => (LucideIcons.searchX, c.textSubtle),
      SuEmptyKind.error => (LucideIcons.circleX, c.negative),
      SuEmptyKind.success => (LucideIcons.circleCheck, c.positive),
    };
    return Semantics(
      container: true,
      explicitChildNodes: true,
      liveRegion: kind == SuEmptyKind.error,
      child: Padding(
        padding: const EdgeInsets.all(SuSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? glyph, size: 48, color: colour),
            const SizedBox(height: SuSpace.s4),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: SuTheme.styleOf(context).heading(SuType.heading(c)),
              ),
            ),
            if (message != null)
              Padding(
                padding: const EdgeInsets.only(top: SuSpace.s2),
                child: Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: SuType.subtle(c),
                ),
              ),
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: SuSpace.s4),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: SuSpace.s2,
                  runSpacing: SuSpace.s2,
                  children: actions,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
