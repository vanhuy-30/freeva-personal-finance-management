import '../l10n/generated/app_localizations.dart';
import 'season.dart';

/// Overview title for the whole holiday.
String seasonTitle(S s, SeasonLook look) => switch (look.season) {
  Season.newYear => s.seasonNewYearTitle(look.year.toString()),
  Season.tet => s.seasonTetTitle,
  Season.reunification || Season.national => s.seasonNationalTitle,
  Season.midAutumn => s.seasonMidAutumnTitle,
  Season.christmas => s.seasonChristmasTitle,
};

/// Name of the holiday itself, shown instead of the date on that day only.
String seasonDayName(S s, Season season) => switch (season) {
  Season.newYear => s.seasonNewYearDay,
  Season.tet => s.seasonTetDay,
  Season.reunification => s.seasonReunificationDay,
  Season.national => s.seasonNationalDay,
  Season.midAutumn => s.seasonMidAutumnDay,
  Season.christmas => s.seasonChristmasDay,
};

/// The line under the logo on the loading screen.
String seasonLoadingLine(S s, SeasonLook look) => switch (look.season) {
  Season.newYear => s.seasonNewYearLoading(look.year.toString()),
  Season.tet => s.seasonTetLoading,
  Season.reunification || Season.national => s.seasonNationalLoading,
  Season.midAutumn => s.seasonMidAutumnLoading,
  Season.christmas => s.seasonChristmasLoading,
};
