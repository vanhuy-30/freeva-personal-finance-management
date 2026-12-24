import '../../../../core/l10n/generated/app_localizations.dart';
import '../../domain/spending_forecast.dart';

/// Tone of a forecast chip or tile; the widget maps it to status tokens.
enum ForecastTone { success, warning, danger, neutral }

/// What the chart says to a screen reader.
String forecastChartLabel(
  S s,
  SpendingForecast f,
  String Function(BigInt) money,
) {
  final total = f.forecastMinor;
  if (total == null) return s.spendForecastSpent(money(f.spentMinor));
  final forecast = money(total);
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
