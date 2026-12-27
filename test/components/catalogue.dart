import 'package:flutter/widgets.dart';
import 'package:sutra_ui/sutra_ui.dart';

/// One example of each component, for the sweeps that apply to all of them.
Map<String, Widget> catalogue() => {
  'scheme_picker': SuSchemePicker(value: null, onChanged: (_) {}),
  'screen_title': const SuScreenTitle(overline: 'Sunday', title: 'Due soon'),
  'figure_card': const SuFigureCard(
    label: 'Next 30 days',
    figure: '₹21,099',
    caption: '4 items, 1 overdue',
  ),
  'record_list': const SuRecordList(
    records: [
      SuRecord(
        title: 'Health insurance',
        detail: 'Overdue by 3 days',
        trailing: '₹18,500',
        tone: SuRecordTone.overdue,
      ),
      SuRecord(title: 'Electricity', detail: 'Due 5 Jan'),
    ],
  ),
  'link': SuLink(label: 'Documentation', onPressed: () {}),
  'breadcrumb': SuBreadcrumb(
    items: [
      SuBreadcrumbItem('Home', onPressed: () {}),
      const SuBreadcrumbItem('Vault'),
    ],
  ),
  'toolbar': SuToolbar(
    label: 'Format',
    children: [SuButton(label: 'Bold', onPressed: () {})],
  ),
  'page_header': SuPageHeader(
    title: 'Items',
    subtitle: '3 saved',
    actions: [SuButton(label: 'Add', onPressed: () {})],
  ),
  'tree': const SuTree(
    selectedId: 'b',
    initiallyExpanded: {'a'},
    nodes: [
      SuTreeNode(
        id: 'a',
        label: 'Folder',
        children: [SuTreeNode(id: 'b', label: 'File')],
      ),
    ],
  ),
  'popover': SuPopover(
    contentBuilder: (_, _) => const Text('Inside'),
    anchorBuilder: (_, toggle, _) => SuButton(label: 'Open', onPressed: toggle),
  ),
  'menu': SuMenu(
    items: const [SuMenuItem(label: 'Copy', onPressed: null)],
    anchorBuilder: (_, toggle, _) =>
        SuButton(label: 'Actions', onPressed: toggle),
  ),
  'field': const SuField(
    label: 'Name',
    info: 'Why',
    errorText: 'Required',
    child: SizedBox(height: 48),
  ),
  'search_field': const SuSearchField(),
  'combo_box': SuComboBox(
    label: 'Fruit',
    options: const ['Apple'],
    onSelected: (_) {},
  ),
  'spin_button': SuSpinButton(label: 'Quantity', value: 2, onChanged: (_) {}),
  'chip': SuChip(
    label: 'Work',
    selected: true,
    onPressed: () {},
    onDeleted: () {},
  ),
  'tag_picker': SuTagPicker(
    label: 'Tags',
    options: const ['Home', 'Work'],
    selected: const {'Work'},
    onChanged: (_) {},
  ),
  'rating': SuRating(label: 'Score', value: 3, onChanged: (_) {}),
  'range_slider': SuRangeSlider(
    label: 'Age',
    start: 20,
    end: 60,
    min: 0,
    max: 100,
    onChanged: (_, _) {},
  ),
  'color_picker': SuColorPicker(
    color: const Color(0xFF0F62FE),
    onChanged: (_) {},
  ),
  'calendar': SuCalendar(
    selected: DateTime(2026, 12, 24),
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
    onChanged: (_) {},
  ),
  'date_picker': SuDatePicker(
    label: 'Expiry',
    value: DateTime(2026, 12, 24),
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
    onChanged: (_) {},
  ),
  'time_picker': SuTimePicker(
    label: 'Time',
    value: const SuTime(9, 30),
    onChanged: (_) {},
  ),
  'skeleton': const SuSkeleton(width: 200),
  'avatar_group': const SuAvatarGroup(names: ['A B', 'C D', 'E F'], max: 2),
  'persona': const SuPersona(name: 'Asha Rao', detail: 'Administrator'),
  'carousel': const SuCarousel(items: [Text('one'), Text('two')], height: 80),
  'stepper': SuStepper(
    current: 1,
    onStep: (_) {},
    steps: const [
      SuStep(title: 'Account', content: Text('one')),
      SuStep(title: 'Confirm', content: Text('two')),
    ],
  ),
  'reorderable_list': SuReorderableList(
    items: const ['First', 'Second'],
    onReorder: (_) {},
  ),
  'paginated_table': const SuPaginatedTable(
    columns: ['Name', 'Kind'],
    rows: [
      ['Mail', 'Login'],
    ],
  ),
  'search_select': SuSearchSelect<int>(
    label: 'Owner',
    multiple: true,
    options: const [SuOption(1, 'Asha'), SuOption(2, 'Ravi')],
    selected: const [SuOption(1, 'Asha')],
    onChanged: (_) {},
  ),
  'data_grid': SuDataGrid<(String, int)>(
    filterable: true,
    pageSize: 2,
    selected: const {('Mail', 3)},
    onSelected: (_) {},
    columns: [
      SuColumn(
        title: 'Name',
        text: (r) => r.$1,
        sortBy: (r) => r.$1,
        width: 100,
        pinned: true,
      ),
      SuColumn(title: 'Uses', text: (r) => '${r.$2}', numeric: true),
    ],
    rows: const [('Mail', 3), ('Bank', 9)],
  ),
  'event_calendar_month': _calendar(SuCalendarView.month),
  'event_calendar_week': _calendar(SuCalendarView.week),
  'event_calendar_day': _calendar(SuCalendarView.day),
  'date_range_picker': SuDateRangePicker(
    label: 'Stay',
    value: SuDateRange(DateTime(2026, 12, 24), DateTime(2026, 12, 28)),
    firstDate: DateTime(2026),
    lastDate: DateTime(2027, 12, 31),
    onChanged: (_) {},
  ),
  'file_upload': SuFileUpload(
    label: 'Attachments',
    hint: 'PDF up to 5 MB',
    onBrowse: () {},
    onRemove: (_) {},
    onRetry: (_) {},
    files: const [
      SuUploadFile(id: 'a', name: 'report.pdf', bytes: 1536, progress: 0.4),
      SuUploadFile(id: 'b', name: 'big.pdf', bytes: 9000000, error: 'Too big'),
    ],
  ),
  'tree_table': SuTreeTable<(String, int)>(
    initiallyExpanded: const {('Assets', 30)},
    columns: [
      SuColumn(title: 'Account', text: (r) => r.$1, sortBy: (r) => r.$1),
      SuColumn(title: 'Total', text: (r) => '${r.$2}', numeric: true),
    ],
    rows: const [
      SuTreeRow(('Assets', 30), children: [SuTreeRow(('Cash', 30))]),
    ],
  ),
  'empty_state': SuEmptyState(
    title: 'No invoices yet',
    message: 'Invoices you create appear here.',
    actions: [SuButton(label: 'New invoice', onPressed: () {})],
  ),
  'view_settings': const SuViewSettingsDialog(
    value: SuViewSettings(sortBy: 'name'),
    sorts: [SuViewField('name', 'Name')],
    groups: [SuViewField('kind', 'Kind')],
    filters: [
      SuViewField('kind', 'Kind', values: ['Login', 'Card']),
    ],
  ),
  'wizard': SuWizard(
    onFinish: () {},
    steps: const [
      SuWizardStep(
        title: 'Account',
        content: SuTextField(label: 'Name'),
      ),
      SuWizardStep(title: 'Confirm', content: Text('Ready')),
    ],
  ),
  'value_help': SuValueHelp<(String, String)>(
    label: 'Supplier',
    keyOf: (r) => r.$1,
    value: const ('S01', 'Acme'),
    onChanged: (_) {},
    columns: [SuColumn(title: 'Name', text: (r) => r.$2)],
  ),
};

Widget _calendar(SuCalendarView view) => SuEventCalendar(
  date: DateTime(2026, 12, 24),
  view: view,
  onDateChanged: (_) {},
  onViewChanged: (_) {},
  onEventTap: (_) {},
  events: [
    SuEvent(
      id: 'a',
      title: 'Standup',
      start: DateTime(2026, 12, 24, 9),
      end: DateTime(2026, 12, 24, 10),
    ),
    SuEvent(
      id: 'b',
      title: 'Review',
      start: DateTime(2026, 12, 24, 9, 30),
      end: DateTime(2026, 12, 24, 11),
      status: SuStatus.warning,
    ),
  ],
);
