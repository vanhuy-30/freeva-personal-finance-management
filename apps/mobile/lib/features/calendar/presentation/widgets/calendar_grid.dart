import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../domain/calendar_month.dart';

/// The month, Monday first: up to three dots under a day, ink on [selected],
/// a ring on today.
class CalendarGrid extends StatelessWidget {
  const CalendarGrid({
    required this.month,
    required this.data,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  /// First day of the month shown.
  final DateTime month;
  final CalendarMonth data;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lead = month.weekday - 1;
    final length = DateUtils.getDaysInMonth(month.year, month.month);
    final iso = DateFormat('yyyy-MM-dd', 'en');
    final cells = <Widget>[
      for (final name in S.of(context).reportWeekdays.split(','))
        ExcludeSemantics(
          child: SizedBox(
            height: 28,
            child: Center(
              child: Text(
                name,
                style: FreevaTypography.label.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.textSecondary,
                ),
              ),
            ),
          ),
        ),
      for (var i = 0; i < lead; i++) const SizedBox(height: 48),
      for (var day = 1; day <= length; day++)
        _DayCell(
          date: DateTime(month.year, month.month, day),
          entry: data.dayOn(iso.format(DateTime(month.year, month.month, day))),
          today:
              iso.format(DateTime(month.year, month.month, day)) == data.today,
          selected:
              iso.format(DateTime(month.year, month.month, day)) == selected,
          onTap: () =>
              onSelect(iso.format(DateTime(month.year, month.month, day))),
        ),
    ];
    return Table(
      children: [
        for (var row = 0; row * 7 < cells.length; row++)
          TableRow(
            children: [
              for (var i = row * 7; i < row * 7 + 7; i++)
                Padding(
                  padding: EdgeInsets.only(top: row == 0 ? 0 : FreevaSpace.s1),
                  child: i < cells.length ? cells[i] : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.entry,
    required this.today,
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final CalendarDay? entry;
  final bool today;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final day = entry;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      onTap: onTap,
      label: S
          .of(context)
          .calendarDayA11y(
            DateFormat.MMMMd(locale).format(date),
            day?.count ?? 0,
          ),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FreevaRadius.sm),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(FreevaRadius.sm),
            color: selected ? c.segmentedSelectedBg : null,
            border: today && !selected
                ? Border.all(color: c.borderStrong, width: 1.5)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${date.day}',
                style: FreevaTypography.bodyM.copyWith(
                  fontWeight: today || selected
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: selected
                      ? c.segmentedSelectedFg
                      : day != null
                      ? c.textPrimary
                      : c.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (day?.hasTransactions ?? false)
                      CalendarDot(color: c.data1),
                    if (day?.hasRecurring ?? false) CalendarDot(color: c.data2),
                    if (day?.hasBills ?? false) CalendarDot(color: c.data3),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CalendarDot extends StatelessWidget {
  const CalendarDot({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 5,
    height: 5,
    margin: const EdgeInsets.symmetric(horizontal: 1),
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// What each dot colour stands for.
class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: FreevaSpace.s4,
      runSpacing: FreevaSpace.s1,
      children: [
        for (final (color, label) in [
          (c.data1, s.calendarSectionTransactions),
          (c.data2, s.calendarSectionRecurring),
          (c.data3, s.calendarSectionBills),
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CalendarDot(color: color),
              const SizedBox(width: FreevaSpace.s1),
              Text(
                label,
                style: FreevaTypography.label.copyWith(
                  fontWeight: FontWeight.w400,
                  color: c.textSecondary,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
