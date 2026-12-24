import '../domain/pace.dart';

const _labels = {
  'short': PaceLabel.short,
  'over': PaceLabel.over,
  'likely_over': PaceLabel.likelyOver,
  'fast': PaceLabel.fast,
  'on_track': PaceLabel.onTrack,
};

/// Null when absent or unreadable: the pace is an extra on every screen that
/// shows it, and must not take the screen down with it.
Pace? parsePace(Object? value) {
  if (value is! Map<String, dynamic>) return null;
  try {
    return _pace(value);
  } catch (_) {
    return null;
  }
}

ExpectedShortfall? _shortfall(Map<String, dynamic>? json) => json == null
    ? null
    : ExpectedShortfall(
        on: DateTime.parse(json['on'] as String),
        amountMinor: BigInt.parse(json['amountMinor'] as String),
        duesMinor: BigInt.parse(json['duesMinor'] as String),
        incomeMinor: BigInt.parse(json['incomeMinor'] as String),
        dailyMinor: BigInt.parse(json['dailyMinor'] as String),
        days: json['days'] as int,
      );

Pace _pace(Map<String, dynamic> json) {
  BigInt money(String key) => BigInt.parse(json[key] as String);
  BigInt? maybe(String key) => json[key] == null ? null : money(key);
  final label = json['label'];
  final top = json['topCategory'] as Map<String, dynamic>?;
  final runsOut = json['runsOutOn'] as String?;
  return Pace(
    currencyCode: json['currencyCode'] as String,
    periodTo: DateTime.parse(
      (json['period'] as Map<String, dynamic>)['to'] as String,
    ),
    label: label == null ? null : _labels[label]!,
    daysLeft: json['daysLeft'] as int,
    limitMinor: maybe('limitMinor'),
    spentMinor: money('spentMinor'),
    remainingMinor: maybe('remainingMinor'),
    usedBps: json['usedBps'] as int?,
    forecastMinor: money('forecastMinor'),
    forecastBps: json['forecastBps'] as int?,
    overPercent: json['overPercent'] as int?,
    topCategoryName: top?['name'] as String?,
    dailyRegularMinor: money('dailyRegularMinor'),
    upcomingMinor: money('upcomingMinor'),
    upcomingCountedMinor: money('upcomingCountedMinor'),
    perDayMinor: maybe('perDayMinor'),
    shortfallMinor: maybe('shortfallMinor'),
    expectedShortfall: _shortfall(
      json['expectedShortfall'] as Map<String, dynamic>?,
    ),
    walletMinor: maybe('walletMinor'),
    incomeAheadMinor: money('incomeAheadMinor'),
    endMinor: maybe('endMinor'),
    endLowMinor: maybe('endLowMinor'),
    endHighMinor: maybe('endHighMinor'),
    runsOutOn: runsOut == null ? null : DateTime.parse(runsOut),
    dues: [
      for (final row in (json['dues'] as List).cast<Map<String, dynamic>>())
        PaceDue(
          dueOn: DateTime.parse(row['date'] as String),
          amountMinor: BigInt.parse(row['amountMinor'] as String),
          kind: PaceDueKind.values.byName(row['kind'] as String),
          name: row['name'] as String,
          ruleId: row['ruleId'] as String?,
          cash: row['cash'] as bool,
        ),
    ],
    excluded: [
      for (final row in (json['excluded'] as List).cast<Map<String, dynamic>>())
        PaceExcluded(
          name: row['name'] as String,
          amountMinor: BigInt.parse(row['amountMinor'] as String),
          date: DateTime.parse(row['date'] as String),
          ruleId: row['ruleId'] as String?,
          categoryId: row['categoryId'] as String?,
        ),
    ],
  );
}
