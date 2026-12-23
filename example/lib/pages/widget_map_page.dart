import 'package:flutter/widgets.dart';
import 'package:sutra_ui/sutra_ui.dart';

import '../widget_map.dart';
import 'page_frame.dart';

class WidgetMapPage extends StatefulWidget {
  const WidgetMapPage({super.key});

  @override
  State<WidgetMapPage> createState() => _WidgetMapPageState();
}

class _WidgetMapPageState extends State<WidgetMapPage> {
  MapStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final rows = [
      for (final w in widgetMap)
        if (_filter == null || w.status == _filter) w,
    ];
    int count(MapStatus s) => widgetMap.where((w) => w.status == s).length;
    final groups = <String>[];
    for (final w in rows) {
      if (!groups.contains(w.group)) groups.add(w.group);
    }
    return PageFrame(
      title: 'Widget map',
      subtitle:
          'Every Material widget and what replaces it in Sutra UI. '
          'Material is never imported.',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: SuSpace.s4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SuSegmented<MapStatus?>(
              options: {
                null: 'All ${widgetMap.length}',
                MapStatus.available: 'Available ${count(MapStatus.available)}',
                MapStatus.planned: 'Planned ${count(MapStatus.planned)}',
                MapStatus.notProvided:
                    'Not provided ${count(MapStatus.notProvided)}',
              },
              value: _filter,
              itemKey: (v) => Key('map-filter-${v?.name ?? 'all'}'),
              onChanged: (v) => setState(() => _filter = v),
            ),
          ),
        ),
        for (final g in groups) ...[
          Padding(
            padding: const EdgeInsets.only(top: SuSpace.s3, bottom: SuSpace.s2),
            child: Text(g, style: SuType.heading(c)),
          ),
          for (final w in rows.where((r) => r.group == g)) _Row(entry: w),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.entry});
  final WidgetMapEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final (label, status) = switch (entry.status) {
      MapStatus.available => ('Available', SuStatus.success),
      MapStatus.planned => ('Planned', SuStatus.warning),
      MapStatus.notProvided => ('Not provided', SuStatus.error),
    };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: SuSpace.s3),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: SuSpace.s1,
        children: [
          SizedBox(
            width: 220,
            child: Text(entry.material, style: SuType.code(c)),
          ),
          SizedBox(
            width: 120,
            child: Align(
              alignment: Alignment.centerLeft,
              child: SuTag(label: label, status: status),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Text(
              [?entry.sutra, ?entry.note].join(' · '),
              style: SuType.subtle(c),
            ),
          ),
        ],
      ),
    );
  }
}
