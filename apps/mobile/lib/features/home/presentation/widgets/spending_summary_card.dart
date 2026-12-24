import 'package:flutter/material.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/balances_hidden_scope.dart';
import '../../../../core/widgets/money_display.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/total_card.dart';
import '../../../budgets/domain/budget.dart';
import '../../../budgets/presentation/widgets/budget_limit_row.dart';
import '../../../budgets/presentation/widgets/pace_labels.dart';
import '../../../spend_forecast/domain/spending_forecast.dart';
import '../../../spend_forecast/presentation/widgets/spend_forecast_chart.dart';
import 'glance_tile.dart';

/// Board MgSpend / MgSpendNone, first card: the amount spent, what the budget
/// still allows (or the month's forecast without a budget), the chart, and
/// what does not count toward the budget.
class SpendingSummaryCard extends StatelessWidget {
  const SpendingSummaryCard({
    required this.spent,
    required this.budget,
    required this.pace,
    required this.forecast,
    required this.period,
    required this.forecastLoading,
    required this.currency,
    required this.digits,
    required this.showLabel,
    required this.onChangeRule,
    super.key,
  });

  final BigInt spent;
  final BudgetSummary? budget;
  final Pace? pace;

  /// Null when forecasts are off or failed: a plain bar replaces the chart.
  final SpendingForecast? forecast;
  final SpendForecastPeriod? period;
  final bool forecastLoading;
  final String currency;
  final int digits;

  /// False under the shortfall card, which already says it.
  final bool showLabel;
  final ValueChanged<String> onChangeRule;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final symbol = MoneyDisplay.symbolFor(currency);
    String money(BigInt v) => '${formatMoneyText(v, digits, locale)} $symbol';
    final b = budget;
    final p = pace;
    final f = forecast;
    final label = showLabel ? p?.label : null;
    final excluded = p?.excluded ?? const <PaceExcluded>[];
    final small = FreevaTypography.bodyS.copyWith(color: c.textSecondary);
    final stats = b == null ? _forecastStats(s, money) : _budgetStats(s, money);
    return Container(
      decoration: totalCardDecoration(c),
      padding: EdgeInsets.fromLTRB(18, 18, 18, excluded.isEmpty ? 18 : 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 24),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    s.spendingSpent,
                    style: small.copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
                if (label != null)
                  GlanceTag(
                    text: paceLabelText(s, label),
                    bg: paceColors(context, label).$1,
                    fg: paceColors(context, label).$2,
                  ),
              ],
            ),
          ),
          const SizedBox(height: FreevaSpace.s2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text.rich(
              TextSpan(
                text: formatMoneyText(spent, digits, locale),
                children: [
                  TextSpan(
                    text: ' $symbol',
                    style: FreevaTypography.bodyL.copyWith(
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
              style: FreevaTypography.moneyDisplayCompact.copyWith(
                letterSpacing: -1,
                color: c.textPrimary,
              ),
            ),
          ),
          if (b != null) ...[
            const SizedBox(height: 6),
            Text(
              s.spendingOfBudgetAmount(
                '${((p?.usedBps ?? b.percentBps) / 100).round()}',
                money(b.limitMinor),
              ),
              style: small,
            ),
          ],
          if (stats.isNotEmpty) ...[
            const SizedBox(height: FreevaSpace.s3),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, stat) in stats.indexed) ...[
                  if (i > 0) const SizedBox(width: FreevaSpace.s3),
                  Expanded(child: stat),
                ],
              ],
            ),
          ],
          if (f != null) ...[
            const SizedBox(height: FreevaSpace.s3),
            SpendForecastChart(forecast: f, period: period, digits: digits),
          ] else if (forecastLoading) ...[
            const SizedBox(height: FreevaSpace.s3),
            const SkeletonBox(height: SpendForecastChart.height),
          ] else if (b != null) ...[
            const SizedBox(height: FreevaSpace.s3),
            FreevaProgressBar(
              value: b.ratio,
              color: budgetUseColor(c, p?.usedBps ?? b.percentBps),
            ),
          ],
          if (excluded.isNotEmpty) ...[
            const SizedBox(height: FreevaSpace.s3),
            Divider(height: 1, color: c.borderDivider),
            for (final item in excluded)
              _Excluded(
                item: item,
                // Still to pay: hidden like the other dues.
                money: item.ruleId == null
                    ? money(item.amountMinor)
                    : maskMoney(context, money(item.amountMinor)),
                onChange: onChangeRule,
              ),
          ],
        ],
      ),
    );
  }

  List<_Stat> _budgetStats(S s, String Function(BigInt) money) {
    final p = pace;
    final remaining = p?.remainingMinor ?? budget!.remainingMinor;
    final over = remaining.isNegative;
    final perDay = p?.perDayMinor;
    return [
      _Stat(
        label: over ? s.spendingOverBy : s.spendingBudgetLeft,
        value: money(remaining.abs()),
        danger: over,
      ),
      if (p != null && perDay != null)
        _Stat(
          label: s.spendingPerDay,
          value: money(perDay),
          danger: perDay == BigInt.zero && p.expectedShortfall != null,
          note: _walletBound(p, remaining, perDay)
              ? s.spendingFromWallet
              : null,
        ),
      if (p != null) _Stat(label: s.spendingDaysLeft, value: '${p.daysLeft}'),
    ];
  }

  /// The wallets, not the budget, set the daily amount.
  static bool _walletBound(Pace p, BigInt remaining, BigInt perDay) {
    if (perDay == BigInt.zero) return false;
    final days = BigInt.from(p.daysLeft < 1 ? 1 : p.daysLeft);
    return perDay < (remaining - p.upcomingCountedMinor) ~/ days;
  }

  List<_Stat> _forecastStats(S s, String Function(BigInt) money) {
    final f = forecast;
    if (f == null) return const [];
    return [
      if (f.ready)
        _Stat(label: s.spendingForecastMonth, value: money(f.forecastMinor!)),
      _Stat(
        label: s.spendForecastLastMonth,
        value: money(f.previousMonthMinor),
      ),
    ];
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.danger = false,
    this.note,
  });

  final String label;
  final String value;
  final bool danger;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final small = FreevaTypography.label.copyWith(
      fontWeight: FontWeight.w400,
      color: c.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(label, style: small),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            style: FreevaTypography.titleM.copyWith(
              color: danger ? c.statusDanger : c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        if (note != null) Text(note!, style: small),
      ],
    );
  }
}

/// "Không tính Học phí 6.230.000 ₫", with a way to change it while it is due.
class _Excluded extends StatelessWidget {
  const _Excluded({
    required this.item,
    required this.money,
    required this.onChange,
  });

  final PaceExcluded item;
  final String money;
  final ValueChanged<String> onChange;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final rule = item.ruleId;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          Expanded(
            child: Text(
              s.spendingExcluded(item.name, money),
              style: FreevaTypography.bodyS.copyWith(color: c.textSecondary),
            ),
          ),
          if (rule != null)
            TextButton(
              onPressed: () => onChange(rule),
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: const EdgeInsetsDirectional.only(start: 10),
                alignment: AlignmentDirectional.centerEnd,
                foregroundColor: c.textLink,
                textStyle: FreevaTypography.bodyS.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(s.spendForecastExcludedChange),
            ),
        ],
      ),
    );
  }
}
