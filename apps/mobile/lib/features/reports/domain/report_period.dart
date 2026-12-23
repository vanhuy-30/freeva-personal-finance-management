import '../../auth/domain/auth_repository.dart';
import 'report.dart';

const maxReportRangeDays = 3660;

/// `YYYY-MM-DD` of the device calendar date, never shifted through UTC.
String calendarDate(DateTime date) => _format(date);

bool isCalendarDate(String value) => _utc(value) != null;

/// Calendar-day distance from [from] to [to]. Negative when [from] is later.
int? daysApart(String from, String to) {
  final start = _utc(from);
  final end = _utc(to);
  if (start == null || end == null) return null;
  return end.difference(start).inDays;
}

String? shiftCalendarDate(String value, int days) {
  final date = _utc(value);
  if (date == null) return null;
  final next = date.add(Duration(days: days));
  if (next.year < 1 || next.year > 9999) return null;
  return _format(next);
}

AuthFailure? invalidPeriod(ReportPeriodQuery query) {
  if (query.kind == ReportPeriodKind.range) {
    final from = query.from;
    final to = query.to;
    final apart = from == null || to == null ? null : daysApart(from, to);
    if (apart == null || apart < 0 || apart > maxReportRangeDays) {
      return const AuthFailure(AuthError.invalidInput);
    }
    return null;
  }
  if (query.from != null || query.to != null) {
    return const AuthFailure(AuthError.invalidInput);
  }
  if (query.on != null && !isCalendarDate(query.on!)) {
    return const AuthFailure(AuthError.invalidInput);
  }
  return null;
}

/// Steps a week, month or year by the inclusive bounds the server already resolved.
/// Month length follows the user's fiscal start, so the client only moves the
/// anchor to the day before [ReportPeriod.from] or the day after [ReportPeriod.to].
ReportPeriodQuery? adjacentPeriod(ReportPeriod period, int direction) {
  if (direction != -1 && direction != 1) return null;
  if (period.kind == ReportPeriodKind.range) return null;
  final anchor = direction < 0 ? period.from : period.to;
  final on = shiftCalendarDate(anchor, direction);
  if (on == null) return null;
  return switch (period.kind) {
    ReportPeriodKind.week => ReportPeriodQuery.week(on: on),
    ReportPeriodKind.month => ReportPeriodQuery.month(on: on),
    _ => ReportPeriodQuery.year(on: on),
  };
}

/// The query that asks for exactly [period] again: its own bounds for a range,
/// else the kind anchored on its first day.
ReportPeriodQuery queryOf(ReportPeriod period) => switch (period.kind) {
  ReportPeriodKind.week => ReportPeriodQuery.week(on: period.from),
  ReportPeriodKind.month => ReportPeriodQuery.month(on: period.from),
  ReportPeriodKind.year => ReportPeriodQuery.year(on: period.from),
  ReportPeriodKind.range => ReportPeriodQuery.range(period.from, period.to),
};

/// Calendar days from [from] to [to], both ends included; null if a date is invalid.
int? periodDays(String from, String to) {
  final apart = daysApart(from, to);
  return apart == null ? null : apart + 1;
}

/// Calendar days in [period], both ends included; null if a date is invalid.
int? periodLength(ReportPeriod period) => periodDays(period.from, period.to);

/// The period right before [period], for "so với kỳ trước". A range moves back
/// by its own length. Null when that would leave the supported dates.
ReportPeriodQuery? previousPeriod(ReportPeriod period) {
  if (period.kind != ReportPeriodKind.range) {
    return adjacentPeriod(period, -1);
  }
  final length = daysApart(period.from, period.to);
  if (length == null) return null;
  final to = shiftCalendarDate(period.from, -1);
  final from = to == null ? null : shiftCalendarDate(to, -length);
  if (from == null || to == null) return null;
  return ReportPeriodQuery.range(from, to);
}

/// While [current] still runs, the same number of days at the start of
/// [previous], so a part month is not held against a whole one. Null once
/// [current] has ended: the whole of [previous] is compared then.
ReportPeriodQuery? comparableRange(
  ReportPeriod previous,
  ReportPeriod current,
  String today,
) {
  final elapsed = daysApart(current.from, today);
  final untilEnd = daysApart(today, current.to);
  if (elapsed == null || untilEnd == null || elapsed < 0 || untilEnd < 0) {
    return null;
  }
  final sameDay = shiftCalendarDate(previous.from, elapsed);
  if (sameDay == null) return null;
  final to = sameDay.compareTo(previous.to) > 0 ? previous.to : sameDay;
  return ReportPeriodQuery.range(previous.from, to);
}

/// Today (device calendar date) falls inside, or before the end of, [period].
/// The "next" button is locked there, since later periods hold nothing.
bool reachesToday(ReportPeriod period, String today) {
  final apart = daysApart(today, period.to);
  return apart != null && apart >= 0;
}

DateTime? _utc(String value) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  if (year < 1 || year > 9999) return null;
  final date = DateTime.utc(year, month, day);
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}

String _format(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
