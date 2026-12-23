import 'package:flutter/widgets.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'page_frame.dart';

class InputsPage extends StatefulWidget {
  const InputsPage({super.key});

  @override
  State<InputsPage> createState() => _InputsPageState();
}

class _InputsPageState extends State<InputsPage> {
  final _name = TextEditingController();
  final _secret = TextEditingController();
  bool _agree = false;
  String _radio = 'a';
  String? _period;
  String _typed = '';

  @override
  void dispose() {
    _name.dispose();
    _secret.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return PageFrame(
      title: 'Inputs',
      subtitle: 'Text, choices and menus. All keyboard accessible.',
      children: [
        Section(
          title: 'Text field',
          note: 'Label above, tinted field, strong bottom border. Error replaces helper.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SuTextField(
                key: const Key('demo-text'),
                controller: _name,
                label: 'Name',
                hint: 'e.g. Production database',
                helper: 'Shown in your vault list',
                onChanged: (v) => setState(() => _typed = v),
              ),
              const SizedBox(height: SuSpace.s4),
              SuTextField(
                key: const Key('demo-secret'),
                controller: _secret,
                label: 'Secret',
                obscure: true,
                helper: 'Show reveals what you typed',
              ),
              const SizedBox(height: SuSpace.s4),
              SuTextField(
                label: 'With an error',
                errorText: _typed.isEmpty ? 'This field is required' : null,
              ),
              const SizedBox(height: SuSpace.s4),
              const SuTextField(
                label: 'Disabled',
                enabled: false,
                hint: 'Not editable',
              ),
            ],
          ),
        ),
        Section(
          title: 'Checkbox',
          child: SuCheckbox(
            key: const Key('demo-checkbox'),
            label: 'I understand there is no recovery',
            value: _agree,
            onChanged: (v) => setState(() => _agree = v),
          ),
        ),
        Section(
          title: 'Radio group',
          child: SuRadioGroup<String>(
            label: 'Rotation',
            options: const {
              'a': 'Every 30 days',
              'b': 'Every 90 days',
              'c': 'Never',
            },
            value: _radio,
            itemKey: (v) => Key('demo-radio-$v'),
            onChanged: (v) => setState(() => _radio = v),
          ),
        ),
        Section(
          title: 'Dropdown',
          child: SuDropdown<String>(
            key: const Key('demo-dropdown'),
            label: 'Reminder',
            hint: 'Choose how often',
            options: const {'d': 'Daily', 'w': 'Weekly', 'm': 'Monthly'},
            value: _period,
            onChanged: (v) => setState(() => _period = v),
          ),
        ),
        Section(
          title: 'Icon buttons',
          child: Wrap(
            children: [
              SuIconButton(
                icon: LucideIcons.copy,
                semanticLabel: 'Copy',
                onPressed: () {},
              ),
              SuIconButton(
                icon: LucideIcons.refreshCw,
                semanticLabel: 'Refresh',
                onPressed: () {},
              ),
              const SuIconButton(
                icon: LucideIcons.trash,
                semanticLabel: 'Delete',
                onPressed: null,
              ),
            ],
          ),
        ),
        Text(
          'Typed: ${_typed.isEmpty ? '—' : _typed}',
          style: SuType.caption(c),
        ),
      ],
    );
  }
}
