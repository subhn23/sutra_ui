import 'package:flutter/widgets.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'page_frame.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  double _progress = 0.4;
  String _result = 'No choice yet';

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return PageFrame(
      title: 'Feedback',
      subtitle: 'Messages, progress, dialogs and toasts.',
      children: [
        Section(
          title: 'Notifications',
          note: 'A coloured bar and icon carry the status; colour is never alone.',
          child: Column(
            children: [
              for (final s in SuStatus.values) ...[
                SuNotification(
                  status: s,
                  title: switch (s) {
                    SuStatus.info => 'Information',
                    SuStatus.success => 'Vault saved',
                    SuStatus.warning => 'Password expires in 3 days',
                    SuStatus.error => 'Could not unlock',
                  },
                  message: 'Supporting detail goes here.',
                  actionLabel: s == SuStatus.warning ? 'Rotate now' : null,
                  onAction: () {},
                ),
                const SizedBox(height: SuSpace.s2),
              ],
            ],
          ),
        ),
        Section(
          title: 'Progress',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SuProgressBar(value: _progress, label: 'Backup'),
              const SizedBox(height: SuSpace.s3),
              SuSlider(
                label: 'Set progress',
                value: _progress * 100,
                min: 0,
                max: 100,
                onChanged: (v) => setState(() => _progress = v / 100),
              ),
              const SizedBox(height: SuSpace.s3),
              const SuProgressBar(label: 'Indeterminate'),
              const SizedBox(height: SuSpace.s4),
              const Row(
                children: [
                  SuSpinner(),
                  SizedBox(width: SuSpace.s3),
                  Text('Deriving key'),
                ],
              ),
            ],
          ),
        ),
        Section(
          title: 'Dialog and toast',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: SuSpace.s3,
                runSpacing: SuSpace.s3,
                children: [
                  SuButton(
                    key: const Key('demo-open-dialog'),
                    label: 'Open dialog',
                    onPressed: () async {
                      final r = await showSuDialog<String>(
                        context,
                        builder: (ctx) => SuDialog(
                          title: 'Delete this item?',
                          actions: [
                            SuButton(
                              label: 'Cancel',
                              kind: SuButtonKind.secondary,
                              onPressed: () => Navigator.of(ctx).pop('cancel'),
                            ),
                            SuButton(
                              label: 'Delete',
                              onPressed: () => Navigator.of(ctx).pop('delete'),
                            ),
                          ],
                          child: const Text('This cannot be undone.'),
                        ),
                      );
                      if (!mounted) return;
                      setState(
                        () => _result = 'Dialog result: ${r ?? 'dismissed'}',
                      );
                    },
                  ),
                  SuButton(
                    key: const Key('demo-show-toast'),
                    label: 'Show toast',
                    kind: SuButtonKind.tertiary,
                    onPressed: () => showSuToast(
                      context,
                      'Saved to vault',
                      status: SuStatus.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SuSpace.s3),
              Text(_result, style: SuType.caption(c)),
            ],
          ),
        ),
        Section(
          title: 'Tooltip',
          note: 'Hover with a mouse to see it.',
          child: const SuTooltip(
            message: 'Copies to clipboard',
            child: Padding(
              padding: EdgeInsets.all(SuSpace.s2),
              child: Text('Hover here'),
            ),
          ),
        ),
      ],
    );
  }
}
