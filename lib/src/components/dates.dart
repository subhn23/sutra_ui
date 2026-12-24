import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../inputs.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'forms.dart';
import 'panels.dart';
import 'pressable.dart';

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// `24 December 2026`. English only until the package supports localisation.
String suFormatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// A first and last day, both included.
@immutable
class SuDateRange {
  SuDateRange(DateTime a, DateTime b)
    : start = _day(a.isAfter(b) ? b : a),
      end = _day(a.isAfter(b) ? a : b);

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  final DateTime start;
  final DateTime end;

  /// Days in the range, counting both ends.
  int get days =>
      DateTime.utc(
        end.year,
        end.month,
        end.day,
      ).difference(DateTime.utc(start.year, start.month, start.day)).inDays +
      1;

  bool contains(DateTime d) {
    final day = _day(d);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  @override
  bool operator ==(Object other) =>
      other is SuDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '${suFormatDate(start)} to ${suFormatDate(end)}';
}

/// A month grid. The week starts on Monday.
class SuCalendar extends StatefulWidget {
  const SuCalendar({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.range,
  });

  final DateTime? selected;

  /// Days to shade, with the two ends filled like a selected day.
  final SuDateRange? range;
  final ValueChanged<DateTime> onChanged;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<SuCalendar> createState() => _SuCalendarState();
}

class _SuCalendarState extends State<SuCalendar> {
  late DateTime _month = _monthOf(widget.selected ?? _initial());

  static DateTime _monthOf(DateTime d) => DateTime(d.year, d.month);
  static DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  DateTime _initial() {
    final now = DateTime.now();
    if (now.isBefore(widget.firstDate)) return widget.firstDate;
    if (now.isAfter(widget.lastDate)) return widget.lastDate;
    return now;
  }

  void _go(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final blanks = _month.weekday - 1;
    final first = _dayOf(widget.firstDate);
    final last = _dayOf(widget.lastDate);
    final title = '${_months[_month.month - 1]} ${_month.year}';
    Widget day(int n) {
      final d = DateTime(_month.year, _month.month, n);
      final range = widget.range;
      final first0 = range != null && range.start == d;
      final last0 = range != null && range.end == d;
      final on =
          first0 ||
          last0 ||
          (widget.selected != null && _dayOf(widget.selected!) == d);
      final inside = range != null && range.contains(d);
      final ok = !d.isBefore(first) && !d.isAfter(last);
      return SuPressable(
        label: [
          suFormatDate(d),
          if (first0) 'range start',
          if (last0) 'range end',
        ].join(', '),
        selected: on || inside,
        minSize: 40,
        onPressed: ok ? () => widget.onChanged(d) : null,
        builder: (_, s) => Container(
          width: double.infinity,
          height: 40,
          alignment: Alignment.center,
          color: on ? c.accent : (inside || s.hover ? c.layerRaised : suClear),
          child: Text(
            '$n',
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.5),
            style: SuType.subtle(
              c,
            ).copyWith(color: on ? c.onAccent : (ok ? c.text : c.borderStrong)),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            SuIconButton(
              icon: LucideIcons.chevronLeft,
              semanticLabel: 'Previous month',
              onPressed: _month.isAfter(_monthOf(first)) ? () => _go(-1) : null,
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: SuType.body(c),
                ),
              ),
            ),
            SuIconButton(
              icon: LucideIcons.chevronRight,
              semanticLabel: 'Next month',
              onPressed: _month.isBefore(_monthOf(last)) ? () => _go(1) : null,
            ),
          ],
        ),
        ExcludeSemantics(
          child: Row(
            children: [
              for (final w in const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])
                Expanded(
                  child: Text(
                    w,
                    textAlign: TextAlign.center,
                    style: SuType.caption(c),
                  ),
                ),
            ],
          ),
        ),
        for (var row = 0; row * 7 < blanks + days; row++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(
                  child: switch (row * 7 + col - blanks + 1) {
                    final n when n >= 1 && n <= days => day(n),
                    _ => const SizedBox(height: 40),
                  },
                ),
            ],
          ),
      ],
    );
  }
}

/// A field that opens a [SuCalendar].
class SuDatePicker extends StatelessWidget {
  const SuDatePicker({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  Widget build(BuildContext context) => SuField(
    label: label,
    child: SuPopover(
      width: 300,
      contentBuilder: (context, close) => SuCalendar(
        selected: value,
        firstDate: firstDate,
        lastDate: lastDate,
        onChanged: (d) {
          onChanged(d);
          close();
        },
      ),
      anchorBuilder: (_, toggle, _) => SuButton(
        label: value == null ? 'Select date' : suFormatDate(value!),
        kind: SuButtonKind.tertiary,
        icon: LucideIcons.calendar,
        onPressed: toggle,
      ),
    ),
  );
}

/// A field that picks a first and a last day in one calendar.
class SuDateRangePicker extends StatelessWidget {
  const SuDateRangePicker({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
  });

  final String label;
  final SuDateRange? value;
  final ValueChanged<SuDateRange> onChanged;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  Widget build(BuildContext context) => SuField(
    label: label,
    child: SuPopover(
      width: 300,
      contentBuilder: (context, close) => _RangeContent(
        picker: this,
        onDone: (range) {
          onChanged(range);
          close();
        },
      ),
      anchorBuilder: (_, toggle, _) => SuButton(
        label: value == null ? 'Select dates' : '$value',
        kind: SuButtonKind.tertiary,
        icon: LucideIcons.calendarRange,
        onPressed: toggle,
      ),
    ),
  );
}

class _RangeContent extends StatefulWidget {
  const _RangeContent({required this.picker, required this.onDone});

  final SuDateRangePicker picker;
  final ValueChanged<SuDateRange> onDone;

  @override
  State<_RangeContent> createState() => _RangeContentState();
}

class _RangeContentState extends State<_RangeContent> {
  DateTime? _start;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    final start = _start;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.all(SuSpace.s2),
            child: Text(
              start == null ? 'Choose the first day' : 'Choose the last day',
              style: SuType.caption(c),
            ),
          ),
        ),
        SuCalendar(
          // While the second day is awaited, only the first is marked.
          selected: start ?? widget.picker.value?.start,
          range: start == null ? widget.picker.value : null,
          firstDate: widget.picker.firstDate,
          lastDate: widget.picker.lastDate,
          onChanged: (d) {
            if (start == null) {
              setState(() => _start = d);
            } else {
              widget.onDone(SuDateRange(start, d));
            }
          },
        ),
      ],
    );
  }
}

/// A 24-hour time of day.
@immutable
class SuTime {
  const SuTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  final int hour;
  final int minute;

  @override
  String toString() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is SuTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);
}

/// Hour and minute steppers.
class SuTimePicker extends StatelessWidget {
  const SuTimePicker({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.minuteStep = 5,
  });

  final String label;
  final SuTime value;
  final ValueChanged<SuTime> onChanged;
  final int minuteStep;

  @override
  Widget build(BuildContext context) => SuField(
    label: '$label: $value',
    child: Wrap(
      spacing: SuSpace.s2,
      runSpacing: SuSpace.s2,
      children: [
        SuSpinButton(
          label: '$label hour',
          value: value.hour,
          max: 23,
          onChanged: (h) => onChanged(SuTime(h, value.minute)),
        ),
        SuSpinButton(
          label: '$label minute',
          value: value.minute,
          max: 59,
          step: minuteStep,
          onChanged: (m) => onChanged(SuTime(value.hour, m)),
        ),
      ],
    ),
  );
}
