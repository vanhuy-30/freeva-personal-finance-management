import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/widgets/balances_hidden_scope.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/money_display.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../domain/budget.dart';
import 'pace_labels.dart';

Color budgetStatusColor(BuildContext context, BudgetStatus status) {
  final c = context.colors;
  return switch (status) {
    BudgetStatus.healthy => c.roleProgress,
    BudgetStatus.warning => FreevaPrimitive.amber500,
    BudgetStatus.critical || BudgetStatus.over => c.statusDanger,
  };
}

String budgetStatusLabel(S s, BudgetStatus status) => switch (status) {
  BudgetStatus.healthy => s.budgetStatusHealthy,
  BudgetStatus.warning => s.budgetStatusWarning,
  BudgetStatus.critical => s.budgetStatusCritical,
  BudgetStatus.over => s.budgetStatusOver,
};

/// "80" or "0,4" for "Đã dùng {percent}%": whole percents without decimals,
/// else one, with the locale's decimal mark.
String budgetPercentText(int bps, String locale) => NumberFormat(
  bps % 100 == 0 ? '#,##0' : '#,##0.0',
  locale,
).format(bps / 100);

/// Progress card used on Reports (month) and the budget editor header. With
/// a [title] (Reports) the title and the status share the first row, the
/// percent sits under it beside the limit, and amounts carry the currency
/// symbol.
class BudgetProgressCard extends StatelessWidget {
  const BudgetProgressCard({
    required this.summary,
    required this.minorDigits,
    this.onTap,
    this.title,
    this.pace,
    super.key,
  });

  final BudgetSummary summary;
  final int minorDigits;
  final VoidCallback? onTap;
  final String? title;

  /// The month in progress only; a finished month just says when it went over.
  final Pace? pace;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final p = pace?.currencyCode == summary.currencyCode ? pace : null;
    final label =
        p?.label ??
        (p == null && summary.status == BudgetStatus.over
            ? PaceLabel.over
            : null);
    final color = label == null
        ? c.roleProgress
        : paceColors(context, label).$2;
    final spent = p?.spentMinor ?? summary.spentMinor;
    final remaining = p?.remainingMinor ?? summary.remainingMinor;
    final percent = budgetPercentText(p?.usedBps ?? summary.percentBps, locale);
    final forecast = p == null ? null : paceForecastLine(s, p);
    final symbol = MoneyDisplay.symbolFor(summary.currencyCode);
    String money(BigInt value) => title == null
        ? formatMoneyText(value, minorDigits, locale)
        : '${formatMoneyText(value, minorDigits, locale)} $symbol';
    final status = label == null
        ? const SizedBox.shrink()
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: paceColors(context, label).$1,
              borderRadius: BorderRadius.circular(FreevaRadius.full),
            ),
            child: Text(
              paceLabelText(s, label),
              style: FreevaTypography.label.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          );
    return FreevaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: FreevaTypography.titleM.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
                status,
              ],
            ),
            const SizedBox(height: FreevaSpace.s3),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    s.budgetUsedPercent(percent),
                    style: FreevaTypography.titleL.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
                Text(
                  s.reportBudgetOf(money(summary.limitMinor)),
                  style: FreevaTypography.bodyS.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ] else
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.budgetUsedPercent(percent),
                    style: FreevaTypography.titleL.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
                status,
              ],
            ),
          const SizedBox(height: FreevaSpace.s3),
          FreevaProgressBar(
            value: summary.limitMinor <= BigInt.zero
                ? 0
                : (spent.toDouble() / summary.limitMinor.toDouble()).clamp(
                    0,
                    1,
                  ),
            color: color,
          ),
          const SizedBox(height: FreevaSpace.s3),
          Row(
            children: [
              Expanded(
                child: _Stat(label: s.budgetSpentLabel, value: money(spent)),
              ),
              const SizedBox(width: FreevaSpace.s3),
              Expanded(
                child: _Stat(
                  label: s.budgetRemainingLabel,
                  value: money(remaining),
                ),
              ),
            ],
          ),
          if (title != null)
            for (final item in p?.excluded ?? const <PaceExcluded>[]) ...[
              const SizedBox(height: FreevaSpace.s2),
              Text(
                s.spendForecastExcluded(
                  item.name,
                  item.ruleId == null
                      ? formatMoneyText(item.amountMinor, minorDigits, locale)
                      : maskMoney(
                          context,
                          formatMoneyText(
                            item.amountMinor,
                            minorDigits,
                            locale,
                          ),
                        ),
                ),
                style: FreevaTypography.label.copyWith(
                  fontWeight: FontWeight.w400,
                  color: c.textSecondary,
                ),
              ),
            ],
          if (title == null) ...[
            const SizedBox(height: FreevaSpace.s2),
            Text(
              s.budgetLimitLine(money(spent), money(summary.limitMinor)),
              style: FreevaTypography.label.copyWith(color: c.textSecondary),
            ),
          ],
          if (forecast != null) ...[
            const SizedBox(height: FreevaSpace.s2),
            Text(
              forecast,
              style: FreevaTypography.label.copyWith(color: c.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.bgSubtle,
        borderRadius: BorderRadius.circular(FreevaRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: FreevaTypography.label.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: FreevaTypography.titleM.copyWith(color: c.textPrimary),
          ),
        ],
      ),
    );
  }
}
