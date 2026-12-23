/// How each Material widget maps to Sutra UI. Kept honest: [available] means
/// it exists and is tested; [planned] means it is on the TODO list;
/// [notProvided] means we deliberately do not offer it, with a reason.
enum MapStatus { available, planned, notProvided }

class WidgetMapEntry {
  const WidgetMapEntry(
    this.group,
    this.material,
    this.status, {
    this.sutra,
    this.note,
  });

  final String group;
  final String material;
  final MapStatus status;
  final String? sutra;
  final String? note;
}

const _a = MapStatus.available;
const _p = MapStatus.planned;
const _n = MapStatus.notProvided;

const widgetMap = <WidgetMapEntry>[
  // Buttons
  WidgetMapEntry(
    'Buttons',
    'ElevatedButton',
    _a,
    sutra: 'SuButton(kind: secondary)',
  ),
  WidgetMapEntry(
    'Buttons',
    'FilledButton',
    _a,
    sutra: 'SuButton(kind: primary)',
  ),
  WidgetMapEntry(
    'Buttons',
    'OutlinedButton',
    _a,
    sutra: 'SuButton(kind: tertiary)',
  ),
  WidgetMapEntry('Buttons', 'TextButton', _a, sutra: 'SuButton(kind: ghost)'),
  WidgetMapEntry('Buttons', 'IconButton', _a, sutra: 'SuIconButton'),
  WidgetMapEntry('Buttons', 'SegmentedButton', _a, sutra: 'SuSegmented'),
  WidgetMapEntry('Buttons', 'ToggleButtons', _a, sutra: 'SuSegmented'),
  WidgetMapEntry(
    'Buttons',
    'FloatingActionButton',
    _n,
    note:
        'Floating, elevated circles hide content and need a shadow. '
        'Put the primary action in the page header or the list.',
  ),
  WidgetMapEntry('Buttons', 'PopupMenuButton', _p, sutra: 'SuMenu'),
  WidgetMapEntry('Buttons', 'MenuAnchor', _p, sutra: 'SuMenu'),
  // Inputs
  WidgetMapEntry('Inputs', 'TextField', _a, sutra: 'SuTextField'),
  WidgetMapEntry('Inputs', 'TextFormField', _a, sutra: 'SuTextField'),
  WidgetMapEntry('Inputs', 'Checkbox', _a, sutra: 'SuCheckbox'),
  WidgetMapEntry('Inputs', 'CheckboxListTile', _a, sutra: 'SuCheckbox'),
  WidgetMapEntry('Inputs', 'Radio', _a, sutra: 'SuRadioGroup'),
  WidgetMapEntry('Inputs', 'RadioListTile', _a, sutra: 'SuRadioGroup'),
  WidgetMapEntry('Inputs', 'Switch', _a, sutra: 'SuSwitchTile'),
  WidgetMapEntry('Inputs', 'SwitchListTile', _a, sutra: 'SuSwitchTile'),
  WidgetMapEntry('Inputs', 'Slider', _a, sutra: 'SuSlider'),
  WidgetMapEntry('Inputs', 'RangeSlider', _p, sutra: 'SuRangeSlider'),
  WidgetMapEntry('Inputs', 'DropdownButton', _a, sutra: 'SuDropdown'),
  WidgetMapEntry('Inputs', 'DropdownMenu', _a, sutra: 'SuDropdown'),
  WidgetMapEntry('Inputs', 'DropdownButtonFormField', _a, sutra: 'SuDropdown'),
  WidgetMapEntry('Inputs', 'SearchBar', _p, sutra: 'SuSearchField'),
  WidgetMapEntry('Inputs', 'Autocomplete', _p, sutra: 'SuComboBox'),
  WidgetMapEntry('Inputs', 'DatePicker', _p, sutra: 'SuDatePicker'),
  WidgetMapEntry('Inputs', 'TimePicker', _p, sutra: 'SuTimePicker'),
  WidgetMapEntry('Inputs', 'Chip', _a, sutra: 'SuTag'),
  WidgetMapEntry('Inputs', 'FilterChip', _p, sutra: 'SuTag(selectable)'),
  WidgetMapEntry('Inputs', 'ChoiceChip', _a, sutra: 'SuSegmented'),
  WidgetMapEntry('Inputs', 'ActionChip', _p, sutra: 'SuTag(onPressed)'),
  WidgetMapEntry('Inputs', 'InputChip', _p, sutra: 'SuTag(onDeleted)'),
  WidgetMapEntry('Inputs', 'Form', _p, sutra: 'SuForm'),
  // Display
  WidgetMapEntry('Display', 'Card', _a, sutra: 'SuCard'),
  WidgetMapEntry('Display', 'ListTile', _a, sutra: 'SuListTile'),
  WidgetMapEntry('Display', 'Divider', _a, sutra: 'SuDivider'),
  WidgetMapEntry(
    'Display',
    'VerticalDivider',
    _a,
    sutra: 'SuDivider(vertical)',
  ),
  WidgetMapEntry(
    'Display',
    'CircleAvatar',
    _a,
    sutra: 'SuAvatar',
    note: 'Square, not circular.',
  ),
  WidgetMapEntry('Display', 'Badge', _a, sutra: 'SuBadge'),
  WidgetMapEntry('Display', 'DataTable', _a, sutra: 'SuDataTable'),
  WidgetMapEntry(
    'Display',
    'PaginatedDataTable',
    _p,
    sutra: 'SuDataTable(pageSize)',
  ),
  WidgetMapEntry('Display', 'Table', _p, sutra: 'SuDataTable'),
  WidgetMapEntry('Display', 'ExpansionTile', _a, sutra: 'SuAccordion'),
  WidgetMapEntry('Display', 'ExpansionPanelList', _a, sutra: 'SuAccordion'),
  WidgetMapEntry('Display', 'Stepper', _p, sutra: 'SuStepper'),
  WidgetMapEntry('Display', 'SelectableText', _a, sutra: 'SuSelectableText'),
  WidgetMapEntry(
    'Display',
    'GridTile',
    _n,
    note: 'Use a Wrap of SuCard instead.',
  ),
  WidgetMapEntry(
    'Display',
    'ReorderableListView',
    _p,
    sutra: 'SuReorderableList',
  ),
  WidgetMapEntry('Display', 'Scrollbar', _p, sutra: 'SuScrollbar'),
  WidgetMapEntry(
    'Display',
    'Dismissible',
    _n,
    note:
        'Swipe gestures are not discoverable on desktop. Use a visible action.',
  ),
  // Feedback
  WidgetMapEntry(
    'Feedback',
    'LinearProgressIndicator',
    _a,
    sutra: 'SuProgressBar',
  ),
  WidgetMapEntry(
    'Feedback',
    'CircularProgressIndicator',
    _a,
    sutra: 'SuSpinner',
  ),
  WidgetMapEntry('Feedback', 'RefreshIndicator', _p, sutra: 'SuRefresh'),
  WidgetMapEntry('Feedback', 'SnackBar', _a, sutra: 'showSuToast'),
  WidgetMapEntry('Feedback', 'MaterialBanner', _a, sutra: 'SuNotification'),
  WidgetMapEntry(
    'Feedback',
    'AlertDialog',
    _a,
    sutra: 'showSuDialog + SuDialog',
  ),
  WidgetMapEntry(
    'Feedback',
    'SimpleDialog',
    _a,
    sutra: 'showSuDialog + SuDialog',
  ),
  WidgetMapEntry('Feedback', 'Dialog', _a, sutra: 'showSuDialog + SuDialog'),
  WidgetMapEntry('Feedback', 'Tooltip', _a, sutra: 'SuTooltip'),
  WidgetMapEntry('Feedback', 'BottomSheet', _p, sutra: 'showSuSheet'),
  WidgetMapEntry(
    'Feedback',
    'ShowDateRangePicker',
    _p,
    sutra: 'SuDatePicker(range)',
  ),
  // Navigation
  WidgetMapEntry('Navigation', 'Scaffold', _a, sutra: 'SuAdaptiveScaffold'),
  WidgetMapEntry(
    'Navigation',
    'NavigationBar',
    _a,
    sutra: 'SuAdaptiveScaffold (compact)',
  ),
  WidgetMapEntry(
    'Navigation',
    'NavigationRail',
    _a,
    sutra: 'SuAdaptiveScaffold (medium)',
  ),
  WidgetMapEntry(
    'Navigation',
    'NavigationDrawer',
    _a,
    sutra: 'SuAdaptiveScaffold (expanded)',
  ),
  WidgetMapEntry(
    'Navigation',
    'Drawer',
    _a,
    sutra: 'SuAdaptiveScaffold (expanded)',
    note: 'A permanent sidebar replaces the hidden drawer.',
  ),
  WidgetMapEntry(
    'Navigation',
    'BottomNavigationBar',
    _a,
    sutra: 'SuAdaptiveScaffold (compact)',
  ),
  WidgetMapEntry('Navigation', 'TabBar', _a, sutra: 'SuTabs'),
  WidgetMapEntry(
    'Navigation',
    'TabBarView',
    _p,
    sutra: 'SuTabs + IndexedStack',
  ),
  WidgetMapEntry('Navigation', 'AppBar', _p, sutra: 'SuPageHeader'),
  WidgetMapEntry(
    'Navigation',
    'SliverAppBar',
    _p,
    sutra: 'SuPageHeader(collapsing)',
  ),
  WidgetMapEntry(
    'Navigation',
    'BottomAppBar',
    _n,
    note: 'Notched bars exist only to host a FAB.',
  ),
  WidgetMapEntry(
    'Navigation',
    'PageView',
    _n,
    note: 'Use Flutter PageView directly; it is not Material.',
  ),
  // Surfaces and effects
  WidgetMapEntry(
    'Surfaces',
    'Material',
    _n,
    note: 'Sutra uses plain DecoratedBox layers.',
  ),
  WidgetMapEntry(
    'Surfaces',
    'InkWell',
    _n,
    note:
        'Ripples are Material motion. Hover, focus and pressed tints are used.',
  ),
  WidgetMapEntry('Surfaces', 'InkResponse', _n, note: 'Same as InkWell.'),
  WidgetMapEntry(
    'Surfaces',
    'Ink',
    _n,
    note: 'No ink layer; use DecoratedBox.',
  ),
  WidgetMapEntry(
    'Surfaces',
    'PhysicalModel',
    _n,
    note: 'Elevation shadows are banned; layers and 1 px borders show depth.',
  ),
  WidgetMapEntry(
    'Surfaces',
    'ThemeData',
    _a,
    sutra: 'SuColors + SuTheme + SuApp(accent)',
  ),
  WidgetMapEntry(
    'Surfaces',
    'ColorScheme.fromSeed',
    _a,
    sutra: 'SuColors.forAccent',
  ),
];
