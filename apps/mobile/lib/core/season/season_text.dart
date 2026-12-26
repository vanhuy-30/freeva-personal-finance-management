import '../l10n/generated/app_localizations.dart';
import 'season.dart';

/// Overview title for the whole holiday; null while it has no scene.
String? seasonTitle(S s, Season season) => switch (season) {
  Season.tet => s.seasonTetTitle,
  _ => null,
};

/// Name of the holiday itself, shown instead of the date on that day only.
String? seasonDayName(S s, Season season) => switch (season) {
  Season.tet => s.seasonTetDay,
  _ => null,
};

/// The line under the logo on the loading screen.
String? seasonLoadingLine(S s, Season season) => switch (season) {
  Season.tet => s.seasonTetLoading,
  _ => null,
};
