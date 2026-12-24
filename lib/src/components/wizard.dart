import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../display.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'pressable.dart';

/// One page of a [SuWizard].
class SuWizardStep {
  const SuWizardStep({
    required this.title,
    required this.content,
    this.validate,
  });

  final String title;
  final Widget content;

  /// Returns what is wrong, or null to move on. May be asynchronous.
  final FutureOr<String?> Function()? validate;
}

/// A multi-step form. Each step is validated before the next opens, earlier
/// steps can be revisited, and what was typed in them is kept.
class SuWizard extends StatefulWidget {
  const SuWizard({
    super.key,
    required this.steps,
    required this.onFinish,
    this.finishLabel = 'Finish',
  });

  final List<SuWizardStep> steps;
  final FutureOr<void> Function() onFinish;
  final String finishLabel;

  @override
  State<SuWizard> createState() => _SuWizardState();
}

class _SuWizardState extends State<SuWizard> {
  int _at = 0;
  String? _error;
  bool _busy = false;

  void _go(int i) => setState(() {
    _at = i;
    _error = null;
  });

  Future<void> _next() async {
    if (_busy) return;
    setState(() => _busy = true);
    String? error;
    try {
      error = await widget.steps[_at].validate?.call();
      if (!mounted) return;
      if (error == null) {
        if (_at == widget.steps.length - 1) {
          await widget.onFinish();
        } else {
          _at++;
        }
      }
    } catch (_) {
      error = 'Something went wrong. Please try again.';
    }
    if (!mounted) return;
    setState(() {
      _error = error;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final last = _at == widget.steps.length - 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          children: [
            for (var i = 0; i < widget.steps.length; i++)
              SuPressable(
                label:
                    'Step ${i + 1}: ${widget.steps[i].title}'
                    '${i < _at ? ', done' : ''}',
                selected: i == _at,
                // Only steps already passed can be opened directly.
                onPressed: i < _at && !_busy ? () => _go(i) : null,
                builder: (_, _) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SuSpace.s3,
                    vertical: SuSpace.s3,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: i == _at ? c.accent : c.border,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (i < _at)
                        Icon(LucideIcons.check, size: 16, color: c.text)
                      else
                        Text('${i + 1}', style: SuType.subtle(c)),
                      const SizedBox(width: SuSpace.s2),
                      Flexible(
                        child: Text(
                          widget.steps[i].title,
                          style: SuType.subtle(c).copyWith(
                            color: i == _at ? c.text : c.textSubtle,
                            fontWeight: i == _at
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: SuSpace.s4),
          // All steps stay built, so their fields keep what was typed. Only
          // the current one takes space, focus and semantics.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < widget.steps.length; i++)
                Offstage(
                  offstage: i != _at,
                  child: ExcludeFocus(
                    excluding: i != _at,
                    child: widget.steps[i].content,
                  ),
                ),
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: SuSpace.s3),
            child: SuNotification(title: _error!, status: SuStatus.error),
          ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            SuButton(
              label: 'Back',
              kind: SuButtonKind.secondary,
              onPressed: _at > 0 && !_busy ? () => _go(_at - 1) : null,
            ),
            SuButton(
              label: _busy ? 'Checking…' : (last ? widget.finishLabel : 'Next'),
              onPressed: _busy ? null : _next,
            ),
          ],
        ),
      ],
    );
  }
}
