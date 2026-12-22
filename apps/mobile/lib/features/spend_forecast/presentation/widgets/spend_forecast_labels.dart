import 'package:intl/intl.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../budgets/domain/pace.dart';
import '../../../budgets/presentation/widgets/pace_labels.dart';
import '../../domain/spending_forecast.dart';

/// Tone of a forecast chip or tile; the widget maps it to status tokens.
enum ForecastTone { success, warning, danger, neutral }

/// The pace chip's text and tone; null without a label (no chip).
(String, ForecastTone)? paceChip(S s, PaceLabel? label) => label == null
    ? null
    : (
        paceLabelText(s, label),
        switch (label) {
          PaceLabel.onTrack => ForecastTone.success,
          PaceLabel.fast => ForecastTone.warning,
          _ => ForecastTone.danger,
        },
      );

/// Month number or name of the fiscal month ("11", "November").
String forecastMonth(S s, String locale, SpendForecastPeriod? period) =>
    period == null
    ? ''
    : DateFormat(
        s.homeMonthPattern,
        locale,
      ).format(DateTime.parse(period.from));

/// Right side of the S.2 legend: the budget, or last month without one.
String forecastCompare(S s, SpendingForecast f, String Function(BigInt) money) {
  final budget = f.budgetLimitMinor;
  return budget == null
      ? s.spendForecastPrevious(money(f.previousMonthMinor))
      : s.spendForecastBudget(money(budget));
}

/// Second S.3 tile: what each day may still take to stay inside the budget,
/// or last month when there is no such figure (no budget, already over, or
/// the last day).
(String label, String value, ForecastTone tone) forecastSideTile(
  S s,
  SpendingForecast f,
  String Function(BigInt) money,
) {
  final remaining = f.pace?.remainingMinor;
  // Short of money, a daily amount would be advice to spend what is not there.
  if (f.pace?.label == PaceLabel.short && remaining != null) {
    return (s.spendForecastBudgetLeft, money(remaining), ForecastTone.neutral);
  }
  final allowance = f.dailyAllowanceMinor;
  if (allowance == null || allowance <= BigInt.zero) {
    return (
      s.spendForecastLastMonth,
      money(f.previousMonthMinor),
      ForecastTone.neutral,
    );
  }
  return (
    s.spendForecastAllowance,
    s.spendForecastAllowanceValue(money(allowance)),
    ForecastTone.success,
  );
}

/// What the S.3 chart says to a screen reader.
String forecastChartLabel(
  S s,
  SpendingForecast f,
  String Function(BigInt) money,
) {
  final forecast = money(f.forecastMinor ?? BigInt.zero);
  final budget = f.budgetLimitMinor;
  return budget == null
      ? s.spendForecastChart(f.daysElapsed, money(f.spentMinor), forecast)
      : s.spendForecastChartBudget(
          f.daysElapsed,
          money(f.spentMinor),
          forecast,
          money(budget),
        );
}
