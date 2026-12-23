import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/widgets/balances_hidden_scope.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/money_display.dart';
import '../../../budgets/domain/pace.dart';
import '../../../net_worth/presentation/widgets/net_worth_labels.dart';
import '../../domain/spending_forecast.dart';
import 'forecast_chip.dart';
import 'spend_forecast_labels.dart';

/// Money with a real minus: "−1.200.000".
String balanceMoney(BigInt v, int digits, String locale) => v.isNegative
    ? '−${formatMoneyText(v.abs(), digits, locale)}'
    : formatMoneyText(v, digits, locale);

/// "Cuối tháng N còn khoảng": the wallets' money at month end, a range, a
/// warning when it runs out, and what the figure is made of.
class SpendForecastBalance extends StatelessWidget {
  const SpendForecastBalance({
    required this.balance,
    required this.period,
    required this.digits,
    this.pace,
    super.key,
  });

  /// Lists what is still to pay, and says so when money is short.
  final Pace? pace;
  final BalanceOutlook balance;
  final SpendForecastPeriod? period;
  final int digits;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    // Wallet money and what follows from it; the spending estimate stays.
    String spending(BigInt v) => balanceMoney(v, digits, locale);
    String money(BigInt v) => maskMoney(context, spending(v));
    final out = balance.runsOutOn;
    final low = balance.endMinor.isNegative;
    final variable = balance.variableAheadMinor;
    final p = pace;
    final shortfall = p?.shortfallMinor;
    final dues = p?.cashDues.toList() ?? const <PaceDue>[];
    return FreevaCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.spendBalanceHeadline(forecastMonth(s, locale, period)),
                  style: FreevaTypography.bodyS.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ),
              if (shortfall != null)
                ForecastChip(label: s.paceShort, tone: ForecastTone.danger),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            money(balance.endMinor),
            maxLines: 1,
            style: FreevaTypography.moneyDisplayCompact.copyWith(
              letterSpacing: -0.8,
              color: low ? c.statusDanger : c.textPrimary,
            ),
          ),
          if (balance.paceKnown) ...[
            const SizedBox(height: 4),
            Text(
              s.spendBalanceRange(
                money(balance.endLowMinor),
                money(balance.endHighMinor),
              ),
              style: FreevaTypography.bodyS.copyWith(
                color: c.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
          if (out != null) ...[
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.statusDanger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(FreevaRadius.md),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.alertTriangle,
                      size: FreevaSize.iconSm,
                      color: c.statusDanger,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.spendBalanceRunsOut(netWorthDate(out, locale)),
                        style: FreevaTypography.bodyS.copyWith(
                          fontWeight: FontWeight.w600,
                          color: c.statusDanger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Divider(height: 1, color: c.borderDivider),
          _Line(label: s.spendBalanceNow, value: money(balance.balanceMinor)),
          if (balance.incomeAheadMinor > BigInt.zero)
            _Line(
              label: s.spendBalanceIncome,
              value: '+${money(balance.incomeAheadMinor)}',
              color: c.moneyIncome,
            ),
          if (balance.billsAheadMinor > BigInt.zero)
            _Line(
              label: s.spendBalanceBills,
              value: '−${money(balance.billsAheadMinor)}',
            ),
          for (final due in dues)
            _Due(
              label: s.spendDueLine(
                due.name.isEmpty ? s.homeUpcomingRecurring : due.name,
                DateFormat('dd/MM', locale).format(due.dueOn),
              ),
              value: money(due.amountMinor),
            ),
          if (variable != null) ...[
            _Line(label: s.spendBalanceDaily, value: '−${spending(variable)}'),
            if (p != null)
              _Due(
                label: s.spendPerDayFormula(
                  spending(p.dailyRegularMinor),
                  p.daysLeft,
                ),
              ),
          ],
          const SizedBox(height: 4),
          Text(
            variable == null ? s.spendBalanceNoDaily : s.spendBalanceNote,
            style: FreevaTypography.label.copyWith(
              fontWeight: FontWeight.w400,
              color: c.textSecondary,
            ),
          ),
          if (shortfall != null) ...[
            const SizedBox(height: 14),
            Divider(height: 1, color: c.borderDivider),
            _Line(
              label: s.spendShortTitle,
              value: '0 ${MoneyDisplay.symbolFor(p!.currencyCode)}',
              color: c.statusDanger,
            ),
            Text(
              s.spendShortBody(
                '${money(shortfall)} ${MoneyDisplay.symbolFor(p.currencyCode)}',
              ),
              style: FreevaTypography.bodyS.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: 12),
            FreevaButton(
              label: s.spendShortDues,
              expand: true,
              onPressed: () => context.push('/me/calendar'),
            ),
            const SizedBox(height: FreevaSpace.s2),
            FreevaButton(
              label: s.spendShortIncome,
              variant: FreevaButtonVariant.secondary,
              expand: true,
              onPressed: () => context.push('/me/recurring/new?type=income'),
            ),
          ],
        ],
      ),
    );
  }
}

/// One indented item under a line: a due, or how a figure was multiplied.
class _Due extends StatelessWidget {
  const _Due({required this.label, this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final style = FreevaTypography.bodyS.copyWith(
      color: context.colors.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          if (value != null) Text(value!, style: style),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: FreevaTypography.bodyM.copyWith(color: c.textSecondary),
            ),
          ),
          Text(
            value,
            style: FreevaTypography.bodyM.copyWith(
              fontWeight: FontWeight.w600,
              color: color ?? c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
