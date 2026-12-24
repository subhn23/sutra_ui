import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../display.dart';
import '../inputs.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'dates.dart';
import 'pressable.dart';

/// An appointment from [start] up to, not including, [end].
@immutable
class SuEvent {
  const SuEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.allDay = false,
    this.status = SuStatus.info,
  });

  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final bool allDay;
  final SuStatus status;

  /// Whether any part of the event falls on [day].
  bool occursOn(DateTime day) {
    final from = DateTime(day.year, day.month, day.day);
    final to = DateTime(day.year, day.month, day.day + 1);
    return start.isBefore(to) && (end.isAfter(from) || start == from);
  }
}

enum SuCalendarView { month, week, day }

/// Where one event sits in a day column.
typedef SuLane = ({SuEvent event, int lane, int lanes, int from, int to});

/// Places the timed events of [day] side by side where they overlap. [from]
/// and [to] are minutes after midnight.
List<SuLane> suLayoutDay(List<SuEvent> events, DateTime day) {
  final midnight = DateTime(day.year, day.month, day.day);
  int minute(DateTime t) {
    if (t.isBefore(midnight)) return 0;
    if (t.day != day.day || t.month != day.month || t.year != day.year) {
      return 24 * 60;
    }
    return t.hour * 60 + t.minute;
  }

  final spans = [
    for (final e in events)
      if (!e.allDay && e.occursOn(day))
        (
          event: e,
          from: math.min(minute(e.start), 24 * 60 - 30),
          to: minute(e.end),
        ),
  ]..sort((a, b) => a.from.compareTo(b.from));

  final out = <SuLane>[];
  var cluster = <({SuEvent event, int lane, int from, int to})>[];
  var ends = <int>[]; // When each lane of the cluster becomes free.
  var clusterEnd = 0;
  void flush() {
    for (final s in cluster) {
      out.add((
        event: s.event,
        lane: s.lane,
        lanes: ends.length,
        from: s.from,
        to: s.to,
      ));
    }
    cluster = [];
    ends = [];
  }

  for (final s in spans) {
    // Short events still take half an hour, so that they can be read.
    final to = math.max(s.to, s.from + 30);
    if (cluster.isNotEmpty && s.from >= clusterEnd) flush();
    var lane = ends.indexWhere((end) => end <= s.from);
    if (lane < 0) {
      lane = ends.length;
      ends.add(to);
    } else {
      ends[lane] = to;
    }
    cluster.add((event: s.event, lane: lane, from: s.from, to: to));
    clusterEnd = cluster.length == 1 ? to : math.max(clusterEnd, to);
  }
  flush();
  return out;
}

const _names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String _time(DateTime t) => SuTime(t.hour, t.minute).toString();

DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Events in a month grid, or a week or day time grid. Weeks start on Monday.
class SuEventCalendar extends StatelessWidget {
  const SuEventCalendar({
    super.key,
    required this.events,
    required this.date,
    required this.view,
    required this.onDateChanged,
    required this.onViewChanged,
    this.onEventTap,
    this.hourHeight = 48,
    this.firstHour = 7,
  });

  final List<SuEvent> events;

  /// The month, week or day on show.
  final DateTime date;
  final SuCalendarView view;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<SuCalendarView> onViewChanged;
  final ValueChanged<SuEvent>? onEventTap;
  final double hourHeight;

  /// Where the week and day grids are first scrolled to.
  final int firstHour;

  DateTime _step(int by) => switch (view) {
    SuCalendarView.month => DateTime(date.year, date.month + by),
    SuCalendarView.week => _addDays(date, 7 * by),
    SuCalendarView.day => _addDays(date, by),
  };

  String _title() => switch (view) {
    SuCalendarView.month => suFormatDate(
      DateTime(date.year, date.month),
    ).substring(2),
    SuCalendarView.week =>
      'Week of ${suFormatDate(_addDays(date, 1 - date.weekday))}',
    SuCalendarView.day => suFormatDate(date),
  };

  String _describe(SuEvent e) => e.allDay
      ? '${e.title}, all day'
      : '${e.title}, ${_time(e.start)} to ${_time(e.end)}';

  Widget _chip(SuColors c, SuEvent e, {bool fill = false}) => SuPressable(
    label: _describe(e),
    minSize: 24,
    onPressed: onEventTap == null ? null : () => onEventTap!(e),
    builder: (_, s) => Container(
      width: double.infinity,
      height: fill ? double.infinity : null,
      padding: const EdgeInsets.symmetric(horizontal: SuSpace.s1),
      alignment: Alignment.topLeft,
      decoration: BoxDecoration(
        color: s.hover ? c.layerRaised : c.layer,
        border: Border(
          left: BorderSide(color: suStatusColor(c, e.status), width: 3),
          bottom: BorderSide(color: c.border),
        ),
      ),
      child: Text(
        e.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: SuType.caption(c).copyWith(color: c.text),
      ),
    ),
  );

  Widget _dayButton(SuColors c, DateTime d, String label, {bool dim = false}) {
    final n = events.where((e) => e.occursOn(d)).length;
    return SuPressable(
      label: '${suFormatDate(d)}, $n ${n == 1 ? 'event' : 'events'}',
      onPressed: () {
        onDateChanged(d);
        onViewChanged(SuCalendarView.day);
      },
      builder: (_, s) => Container(
        width: double.infinity,
        color: s.hover ? c.layerRaised : suClear,
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          style: SuType.caption(c).copyWith(color: dim ? c.textSubtle : c.text),
        ),
      ),
    );
  }

  Widget _month(BuildContext context, SuColors c) {
    final first = DateTime(date.year, date.month);
    final start = _addDays(first, 1 - first.weekday);
    final days = DateTime(date.year, date.month + 1, 0).day;
    final weeks = ((first.weekday - 1 + days) / 7).ceil();
    return LayoutBuilder(
      builder: (context, box) {
        // Narrow cells show a count instead of titles.
        final compact = box.maxWidth < 560;
        Widget cell(DateTime d) {
          final on = [
            for (final e in events)
              if (e.occursOn(d)) e,
          ];
          final dim = d.month != date.month;
          return Container(
            constraints: BoxConstraints(minHeight: compact ? 48 : 96),
            decoration: BoxDecoration(
              color: dim ? c.background : c.layer,
              border: Border(
                right: BorderSide(color: c.border),
                bottom: BorderSide(color: c.border),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dayButton(c, d, '${d.day}', dim: dim),
                if (compact && on.isNotEmpty)
                  ExcludeSemantics(
                    child: Text(
                      '•${on.length}',
                      maxLines: 1,
                      style: SuType.caption(c).copyWith(color: c.accentText),
                    ),
                  ),
                if (!compact) ...[
                  for (final e in on.take(2)) _chip(c, e),
                  if (on.length > 2)
                    Text('+${on.length - 2} more', style: SuType.caption(c)),
                ],
              ],
            ),
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Row(
                children: [
                  for (final n in _names)
                    Expanded(
                      child: Text(
                        compact ? n.substring(0, 2) : n,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: SuType.caption(c),
                      ),
                    ),
                ],
              ),
            ),
            for (var w = 0; w < weeks; w++)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(child: cell(_addDays(start, w * 7 + i))),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _timeGrid(BuildContext context, SuColors c, List<DateTime> days) {
    const gutter = 48.0;
    final scale = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final width = math.max((box.maxWidth - gutter) / days.length, 112.0);
        Widget column(DateTime d) => Container(
          width: width,
          height: hourHeight * 24,
          decoration: BoxDecoration(
            border: Border(right: BorderSide(color: c.border)),
          ),
          child: Stack(
            children: [
              for (var h = 1; h < 24; h++)
                Positioned(
                  top: h * hourHeight,
                  left: 0,
                  right: 0,
                  child: Container(height: 1, color: c.border),
                ),
              for (final l in suLayoutDay(events, d))
                Positioned(
                  top: l.from / 60 * hourHeight,
                  height: (l.to - l.from) / 60 * hourHeight,
                  left: l.lane * width / l.lanes,
                  width: width / l.lanes,
                  child: ClipRect(child: _chip(c, l.event, fill: true)),
                ),
            ],
          ),
        );

        // Open with the chosen day in view.
        final overflow = gutter + width * days.length - box.maxWidth;
        final index = math.max(days.indexWhere((d) => d.day == date.day), 0);

        return _Scroller(
          key: ValueKey((view, date, 'across')),
          axis: Axis.horizontal,
          offset: (index * width).clamp(0.0, math.max(overflow, 0.0)),
          child: SizedBox(
            width: gutter + width * days.length,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: gutter),
                    for (final d in days)
                      SizedBox(
                        width: width,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _dayButton(
                              c,
                              d,
                              '${_names[d.weekday - 1]} ${d.day}',
                            ),
                            for (final e in events)
                              if (e.allDay && e.occursOn(d)) _chip(c, e),
                          ],
                        ),
                      ),
                  ],
                ),
                SizedBox(
                  height: hourHeight * 10,
                  child: _Scroller(
                    key: ValueKey((view, date)),
                    offset: firstHour * hourHeight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: gutter,
                          height: hourHeight * 24,
                          child: Stack(
                            children: [
                              for (var h = 0; h < 24; h++)
                                Positioned(
                                  top: h * hourHeight,
                                  left: SuSpace.s1,
                                  child: Text(
                                    SuTime(h, 0).toString(),
                                    textScaler: scale.clamp(
                                      maxScaleFactor: 1.2,
                                    ),
                                    style: SuType.caption(c),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        for (final d in days) column(d),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final monday = _addDays(date, 1 - date.weekday);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: SuSpace.s2,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SuIconButton(
                  icon: LucideIcons.chevronLeft,
                  semanticLabel: 'Previous ${view.name}',
                  onPressed: () => onDateChanged(_step(-1)),
                ),
                Flexible(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(_title().trim(), style: SuType.body(c)),
                  ),
                ),
                SuIconButton(
                  icon: LucideIcons.chevronRight,
                  semanticLabel: 'Next ${view.name}',
                  onPressed: () => onDateChanged(_step(1)),
                ),
              ],
            ),
            SuSegmented<SuCalendarView>(
              options: const {
                SuCalendarView.month: 'Month',
                SuCalendarView.week: 'Week',
                SuCalendarView.day: 'Day',
              },
              value: view,
              onChanged: onViewChanged,
            ),
          ],
        ),
        const SizedBox(height: SuSpace.s2),
        switch (view) {
          SuCalendarView.month => _month(context, c),
          SuCalendarView.week => _timeGrid(context, c, [
            for (var i = 0; i < 7; i++) _addDays(monday, i),
          ]),
          SuCalendarView.day => _timeGrid(context, c, [
            DateTime(date.year, date.month, date.day),
          ]),
        },
      ],
    );
  }
}

/// A scroll view that starts at [offset] and owns its controller.
class _Scroller extends StatefulWidget {
  const _Scroller({
    super.key,
    required this.offset,
    required this.child,
    this.axis = Axis.vertical,
  });

  final double offset;
  final Axis axis;
  final Widget child;

  @override
  State<_Scroller> createState() => _ScrollerState();
}

class _ScrollerState extends State<_Scroller> {
  late final _controller = ScrollController(
    initialScrollOffset: widget.offset,
    keepScrollOffset: false,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _controller,
    scrollDirection: widget.axis,
    child: widget.child,
  );
}
