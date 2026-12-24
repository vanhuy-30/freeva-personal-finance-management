import 'package:flutter/material.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/pace.dart';

String paceLabelText(S s, PaceLabel label) => switch (label) {
  PaceLabel.short => s.paceShort,
  PaceLabel.over => s.paceOver,
  PaceLabel.likelyOver => s.paceLikelyOver,
  PaceLabel.fast => s.paceFast,
  PaceLabel.onTrack => s.paceOnTrack,
};

/// Tag background and text colours: red only for what has happened or for
/// money that will be missing; a forecast is amber. Bars and rings show how
/// much is used instead (`budgetUseColor`).
(Color, Color) paceColors(BuildContext context, PaceLabel label) {
  final c = context.colors;
  return switch (label) {
    PaceLabel.onTrack => (c.statusSuccessBg, c.statusSuccess),
    PaceLabel.fast ||
    PaceLabel.likelyOver => (c.statusWarningBg, c.statusWarning),
    _ => (c.statusDangerBg, c.statusDanger),
  };
}

/// "Dự báo vượt 4%, chủ yếu ăn uống" or "Dự báo cả tháng 86%"; null while
/// the month is too young to say.
String? paceForecastLine(S s, Pace pace) {
  final over = pace.overPercent;
  if (pace.label == null) return null;
  if (over != null && over > 0) {
    final top = pace.topCategoryName;
    return top == null
        ? s.paceForecastOver('$over')
        : s.paceForecastOverTop('$over', top.toLowerCase());
  }
  final bps = pace.forecastBps;
  return bps == null ? null : s.paceForecastShare('${(bps / 100).round()}');
}
