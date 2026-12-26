import '../../../core/season/season.dart';

/// One row of the server's `season.schedule`:
/// `"2027-01-27 2027-02-15 2027-02-06: tet"` (first day, last day, the holiday
/// itself). Days are the phone's local days.
class SeasonPeriod {
  const SeasonPeriod(this.season, this.from, this.to, this.main);

  final Season season;
  final String from;
  final String to;
  final String main;

  /// Names this holiday of this year.
  String get id => '${season.key} $from';

  int get mainYear => int.parse(main.substring(0, 4));

  static final _row = RegExp(
    r'^(\d{4}-\d{2}-\d{2}) (\d{4}-\d{2}-\d{2}) (\d{4}-\d{2}-\d{2}): (\w+)$',
  );

  /// Null for a row this version cannot read (a newer server's season).
  static SeasonPeriod? parse(String row) {
    final match = _row.firstMatch(row);
    if (match == null) return null;
    final season = Season.values.where((s) => s.key == match[4]).firstOrNull;
    if (season == null) return null;
    return SeasonPeriod(season, match[1]!, match[2]!, match[3]!);
  }

  bool contains(String day) =>
      from.compareTo(day) <= 0 && day.compareTo(to) <= 0;
}

/// `2027-02-06` for the local date of [time].
String seasonDay(DateTime time) =>
    '${time.year.toString().padLeft(4, '0')}-'
    '${time.month.toString().padLeft(2, '0')}-'
    '${time.day.toString().padLeft(2, '0')}';

/// Who sees a holiday (owner, 26/12/2026). Tết and Trung thu follow the app
/// language too, so Vietnamese people abroad keep them. 30/4 and 2/9 follow
/// only the phone's region: they are a sensitive subject for some of them.
bool seasonIsFor(Season season, {required String language, String? region}) {
  final inVietnam = region?.toUpperCase() == 'VN';
  return switch (season) {
    Season.newYear || Season.christmas => true,
    Season.tet || Season.midAutumn => inVietnam || language == 'vi',
    Season.reunification || Season.national => inVietnam,
  };
}

/// The period of [schedule] running at [now] for this person.
SeasonPeriod? currentSeason(
  List<String> schedule, {
  required DateTime now,
  required String language,
  String? region,
}) {
  final day = seasonDay(now);
  for (final row in schedule) {
    final period = SeasonPeriod.parse(row);
    if (period == null || !period.contains(day)) continue;
    if (seasonIsFor(period.season, language: language, region: region)) {
      return period;
    }
  }
  return null;
}
