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

/// A month grid. The week starts on Monday.
class SuCalendar extends StatefulWidget {
  const SuCalendar({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime? selected;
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
      final on = widget.selected != null && _dayOf(widget.selected!) == d;
      final ok = !d.isBefore(first) && !d.isAfter(last);
      return SuPressable(
        label: suFormatDate(d),
        selected: on,
        minSize: 40,
        onPressed: ok ? () => widget.onChanged(d) : null,
        builder: (_, s) => Container(
          width: double.infinity,
          height: 40,
          alignment: Alignment.center,
          color: on ? c.accent : (s.hover ? c.layerRaised : suClear),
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
