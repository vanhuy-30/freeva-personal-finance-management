import 'package:intl/intl.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../domain/report.dart';
import '../../domain/report_period.dart';

/// Title and optional second line of the period navigator, for example
/// "Tháng 10, 2026" over "01/10 – 31/10".
class PeriodTitle {
  const PeriodTitle(this.title, this.subtitle);

  final String title;
  final String? subtitle;
}

PeriodTitle periodTitle(S s, ReportPeriod period, String locale) {
  final from = DateTime.parse(period.from);
  final to = DateTime.parse(period.to);
  final short = DateFormat(s.reportShortDatePattern, locale);
  final span = s.reportPeriod(short.format(from), short.format(to));
  switch (period.kind) {
    case ReportPeriodKind.month:
      if (from.day != 1) return PeriodTitle(span, null);
      final name = DateFormat(s.reportMonthTitlePattern, locale).format(from);
      return PeriodTitle(name, span);
    case ReportPeriodKind.year:
      return PeriodTitle(s.reportYearTitle('${from.year}'), span);
    case ReportPeriodKind.week:
      return PeriodTitle(span, '${to.year}');
    case ReportPeriodKind.range:
      final days = (daysApart(period.from, period.to) ?? 0) + 1;
      return PeriodTitle(span, s.reportRangeDays(days));
  }
}

/// "so cùng kỳ" while the period runs, else "so tháng 9"…: the grey words
/// after a change. A custom range has no comparison, so it has no words either.
String? compareLabel(
  S s,
  ReportPeriod period,
  String locale, {
  required bool running,
}) => switch (period.kind) {
  ReportPeriodKind.range => null,
  _ when running => s.reportCompareSame,
  ReportPeriodKind.week => s.reportCompareWeek,
  ReportPeriodKind.month => switch (_monthBefore(s, period, locale)) {
    final month? => s.reportCompareMonth(month),
    null => s.reportComparePeriod,
  },
  ReportPeriodKind.year => s.reportCompareYear,
};

/// The wallet total is a balance at a moment: held against the start.
String? balanceCompareLabel(S s, ReportPeriodKind kind) => switch (kind) {
  ReportPeriodKind.range => null,
  ReportPeriodKind.week => s.reportCompareWeekStart,
  ReportPeriodKind.month => s.reportCompareMonthStart,
  ReportPeriodKind.year => s.reportCompareYearStart,
};

/// "So với 21 ngày đầu tháng 10" while the period runs, "So với tháng 9" once
/// it has ended: what every change on the screen is held against. Null for a
/// custom range, which is not compared.
String? comparisonLine(
  S s,
  ReportPeriod period,
  String locale, {
  required String today,
}) {
  final from = DateTime.parse(period.from);
  final elapsed = (daysApart(period.from, today) ?? 0) + 1;
  final running = elapsed > 0 && today.compareTo(period.to) <= 0;
  switch (period.kind) {
    case ReportPeriodKind.range:
      return null;
    case ReportPeriodKind.week:
      return running && elapsed < DateTime.daysPerWeek
          ? s.reportVsWeekDays(elapsed)
          : s.reportVsWeek;
    case ReportPeriodKind.year:
      final year = '${from.year - 1}';
      return running ? s.reportVsYearSame(year) : s.reportVsYear(year);
    case ReportPeriodKind.month:
      // A month shorter than the days gone by is compared as a whole.
      final before = DateTime.utc(from.year, from.month - 1, from.day);
      final length = DateTime.utc(
        from.year,
        from.month,
        from.day,
      ).difference(before).inDays;
      final part = running && elapsed < length;
      final month = _monthBefore(s, period, locale);
      if (month == null) {
        return part ? s.reportVsPeriodDays(elapsed) : s.reportVsPeriod;
      }
      return part
          ? s.reportVsMonthDays(elapsed, month)
          : s.reportVsMonth(month);
  }
}

/// "10" or "October"; null when the month does not start on day 1, so it
/// spans two calendar months.
String? _monthBefore(S s, ReportPeriod period, String locale) {
  final from = DateTime.parse(period.from);
  return from.day == 1
      ? DateFormat(
          s.homeMonthPattern,
          locale,
        ).format(DateTime(from.year, from.month - 1))
      : null;
}

/// "Trong tháng 11", "Trong tuần", "Trong năm 2026": which period a card's
/// figures are about.
String inPeriodLabel(S s, ReportPeriod period) {
  final from = DateTime.parse(period.from);
  final to = DateTime.parse(period.to);
  return switch (period.kind) {
    ReportPeriodKind.week => s.reportInWeek,
    ReportPeriodKind.month => s.reportInMonth(
      '${from.day == 1 ? from.month : to.month}',
    ),
    ReportPeriodKind.year => s.reportInYear('${from.year}'),
    ReportPeriodKind.range => s.reportInRange,
  };
}

String backLabel(S s, ReportPeriodKind kind) => switch (kind) {
  ReportPeriodKind.week => s.reportBackWeek,
  ReportPeriodKind.year => s.reportBackYear,
  _ => s.reportBackMonth,
};
