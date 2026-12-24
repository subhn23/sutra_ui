import 'package:flutter/widgets.dart';
import 'package:sutra_ui/sutra_ui.dart';

import '../component_examples.dart';

class ComponentsPage extends StatelessWidget {
  const ComponentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final examples = componentExamples().entries.toList();
    return ListView.builder(
      padding: const EdgeInsets.all(SuSpace.s5),
      itemCount: examples.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: SuSpace.s6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(examples[i].key.replaceAll('_', ' '), style: SuType.code(c)),
            const SizedBox(height: SuSpace.s2),
            examples[i].value,
          ],
        ),
      ),
    );
  }
}
