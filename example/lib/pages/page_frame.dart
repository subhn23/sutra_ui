import 'package:flutter/widgets.dart';
import 'package:sutra_ui/sutra_ui.dart';

/// Scrollable, centred page with a title, used by every gallery section.
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: ListView(
          padding: const EdgeInsets.all(SuSpace.s5),
          children: [
            Text(title, style: SuType.title(c)),
            const SizedBox(height: SuSpace.s1),
            Text(subtitle, style: SuType.subtle(c)),
            const SizedBox(height: SuSpace.s5),
            ...children,
          ],
        ),
      ),
    );
  }
}

class Section extends StatelessWidget {
  const Section({
    super.key,
    required this.title,
    required this.child,
    this.note,
  });

  final String title;
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: SuSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: SuType.heading(c)),
          if (note != null) ...[
            const SizedBox(height: SuSpace.s1),
            Text(note!, style: SuType.subtle(c)),
          ],
          const SizedBox(height: SuSpace.s3),
          SizedBox(
            width: double.infinity,
            child: SuCard(child: child),
          ),
        ],
      ),
    );
  }
}
