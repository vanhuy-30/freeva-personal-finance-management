/// The holidays the app can dress up for (MOB-P6-027). [key] is the value in
/// the server's `season.schedule`.
enum Season {
  newYear('new_year'),
  tet('tet'),
  reunification('reunification'),
  national('national'),
  midAutumn('mid_autumn'),
  christmas('christmas');

  const Season(this.key);
  final String key;
}

/// How much of a holiday scene this phone draws. [still]: one picture, nothing
/// moves. [light]: a few falling pieces. [full]: everything on the board.
enum DecorTier { still, light, full }

/// What the app wears right now.
class SeasonLook {
  const SeasonLook({
    required this.season,
    required this.tier,
    required this.year,
    this.mainDay = false,
  });

  final Season season;
  final DecorTier tier;

  /// The year the holiday itself falls in: 2027 already on 30/12/2026.
  final int year;

  /// Today is the holiday itself (mùng 1), not the days around it.
  final bool mainDay;

  @override
  bool operator ==(Object other) =>
      other is SeasonLook &&
      other.season == season &&
      other.tier == tier &&
      other.year == year &&
      other.mainDay == mainDay;

  @override
  int get hashCode => Object.hash(season, tier, year, mainDay);
}
