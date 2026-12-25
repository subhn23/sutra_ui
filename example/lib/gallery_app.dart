import 'package:flutter/widgets.dart';
import 'package:sutra_ui/sutra_ui.dart';

import 'pages/appearance_page.dart';
import 'pages/components_page.dart';
import 'pages/content_page.dart';
import 'pages/controls_page.dart';
import 'pages/feedback_page.dart';
import 'pages/inputs_page.dart';
import 'pages/widget_map_page.dart';
import 'pages/foundations_page.dart';
import 'pages/layout_page.dart';

enum ThemeChoice { system, light, dark }

class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key, this.initialBrightness});

  /// null follows the system.
  final Brightness? initialBrightness;

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  late ThemeChoice _choice = switch (widget.initialBrightness) {
    null => ThemeChoice.system,
    Brightness.light => ThemeChoice.light,
    Brightness.dark => ThemeChoice.dark,
  };

  Brightness? get _brightness => switch (_choice) {
    ThemeChoice.system => null,
    ThemeChoice.light => Brightness.light,
    ThemeChoice.dark => Brightness.dark,
  };

  SuAccentChoice _accent = SuAccentChoice.preset(SuAccents.cobalt);
  SuStyle _style = SuStyle.sharp;

  @override
  Widget build(BuildContext context) => SuApp(
    title: 'Sutra UI Gallery',
    brightness: _brightness,
    style: _style,
    // Cobalt is the sharp design's own; other designs keep theirs until another
    // accent is picked.
    accent: _style != SuStyle.sharp && _accent.seed == SuAccents.cobalt.seed
        ? null
        : _accent.seed,
    home: GalleryShell(
      choice: _choice,
      onChoice: (c) => setState(() => _choice = c),
      accent: _accent,
      onAccent: (a) => setState(() => _accent = a),
      onStyle: (s) => setState(() => _style = s),
    ),
  );
}

const _destinations = [
  SuDestination(label: 'Foundations', icon: LucideIcons.palette),
  SuDestination(label: 'Appearance', icon: LucideIcons.pipette),
  SuDestination(label: 'Controls', icon: LucideIcons.slidersHorizontal),
  SuDestination(label: 'Inputs', icon: LucideIcons.textCursorInput),
  SuDestination(label: 'Feedback', icon: LucideIcons.bell),
  SuDestination(label: 'Content', icon: LucideIcons.table),
  SuDestination(label: 'Layout', icon: LucideIcons.layoutPanelLeft),
  SuDestination(label: 'Widget map', icon: LucideIcons.map),
  SuDestination(label: 'Components', icon: LucideIcons.blocks),
];

class GalleryShell extends StatefulWidget {
  const GalleryShell({
    super.key,
    required this.choice,
    required this.onChoice,
    required this.accent,
    required this.onAccent,
    required this.onStyle,
  });

  final ValueChanged<SuStyle> onStyle;
  final ThemeChoice choice;
  final ValueChanged<ThemeChoice> onChoice;
  final SuAccentChoice accent;
  final ValueChanged<SuAccentChoice> onAccent;

  @override
  State<GalleryShell> createState() => _GalleryShellState();
}

class _GalleryShellState extends State<GalleryShell> {
  int _index = 0;

  Widget _page() => switch (_index) {
    0 => const FoundationsPage(),
    1 => AppearancePage(accent: widget.accent, onAccent: widget.onAccent),
    2 => const ControlsPage(),
    3 => const InputsPage(),
    4 => const FeedbackPage(),
    5 => const ContentPage(),
    6 => const LayoutPage(),
    7 => const WidgetMapPage(),
    _ => const ComponentsPage(),
  };

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return SuAdaptiveScaffold(
      destinations: _destinations,
      selectedIndex: _index,
      onSelected: (i) => setState(() => _index = i),
      sidebarHeader: Row(
        children: [
          Icon(LucideIcons.layers, color: c.accent, size: 24),
          const SizedBox(width: SuSpace.s2),
          Text('Sutra UI', style: SuType.heading(c)),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TopBar(
            choice: widget.choice,
            onChoice: widget.onChoice,
            onStyle: widget.onStyle,
          ),
          Expanded(
            child: KeyedSubtree(key: ValueKey(_index), child: _page()),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.choice,
    required this.onChoice,
    required this.onStyle,
  });

  final ValueChanged<SuStyle> onStyle;

  final ThemeChoice choice;
  final ValueChanged<ThemeChoice> onChoice;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final size = WindowSize.of(context);
    final width = MediaQuery.sizeOf(context).width.round();
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SuSpace.s5,
        vertical: SuSpace.s3,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: SuSpace.s4,
        runSpacing: SuSpace.s2,
        children: [
          Text(
            'Window: ${size.name} · $width px',
            key: const Key('window-size'),
            style: SuType.code(c),
          ),
          SuSegmented<SuStyle>(
            options: {for (final s in SuStyle.all) s: s.name},
            value: SuTheme.styleOf(context),
            itemKey: (s) => Key('style-${s.id}'),
            onChanged: onStyle,
          ),
          SuSegmented<ThemeChoice>(
            options: const {
              ThemeChoice.system: 'System',
              ThemeChoice.light: 'Light',
              ThemeChoice.dark: 'Dark',
            },
            value: choice,
            itemKey: (v) => Key('theme-${v.name}'),
            onChanged: onChoice,
          ),
        ],
      ),
    );
  }
}
