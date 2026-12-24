import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/balances_hidden_scope.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/money_display.dart';
import '../../../../core/widgets/total_card.dart';
import '../../../budgets/domain/pace.dart';

/// Board MgSpendOut: how much the wallets will miss this month, from when, and
/// the sum it comes from. Shown only when what is due cannot be paid.
class SpendingShortfallCard extends StatelessWidget {
  const SpendingShortfallCard({
    required this.pace,
    required this.shortfall,
    required this.month,
    required this.digits,
    super.key,
  });

  static const _maxDues = 3;

  final Pace pace;
  final ExpectedShortfall shortfall;

  /// "11" or "November".
  final String month;
  final int digits;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final symbol = MoneyDisplay.symbolFor(pace.currencyCode);
    String number(BigInt v) => formatMoneyText(v, digits, locale);
    // Wallet money and what follows from it; the spending estimate stays.
    String hidden(BigInt v) => maskMoney(context, number(v));
    String day(DateTime date) => DateFormat('dd/MM', locale).format(date);
    final wallet = pace.walletMinor ?? BigInt.zero;
    final dues = [
      for (final due in pace.cashDues)
        if (!due.dueOn.isAfter(shortfall.on)) due,
    ];
    final sameDay = dues.map((due) => due.dueOn).toSet().length == 1;
    final largest = [...dues]
      ..sort((a, b) => b.amountMinor.compareTo(a.amountMinor));
    final shown = largest.take(_maxDues).toList();
    final rest = largest.length - shown.length;
    return Container(
      decoration: totalCardDecoration(c)
          .copyWith(border: Border.all(color: c.borderDanger)),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.statusDangerBg,
                  borderRadius: BorderRadius.circular(FreevaRadius.sm),
                ),
                child: Icon(
                  LucideIcons.triangleAlert,
                  size: FreevaSize.iconInline,
                  color: c.statusDanger,
                ),
              ),
              const SizedBox(width: FreevaSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.spendingShortMonth(month),
                      style: FreevaTypography.bodyS.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.spendingShortAmount(
                        '${hidden(shortfall.amountMinor)} $symbol',
                      ),
                      style: FreevaTypography.titleL.copyWith(
                        color: c.statusDanger,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: FreevaSpace.s3),
          Text(
            _reason(s, dues, day),
            style: FreevaTypography.bodyM.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: FreevaSpace.s3),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.bgSubtle,
              borderRadius: BorderRadius.circular(FreevaRadius.md),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(
                children: [
                  _Line(
                    label: s.spendingShortWallet,
                    value:
                        '${wallet.isNegative ? '−' : ''}'
                        '${hidden(wallet.abs())} $symbol',
                  ),
                  if (shortfall.incomeMinor > BigInt.zero)
                    _Line(
                      label: s.spendingShortIncome,
                      value: '+${hidden(shortfall.incomeMinor)} $symbol',
                    ),
                  if (dues.isNotEmpty)
                    _Line(
                      label: sameDay
                          ? s.spendingShortDue(day(dues.first.dueOn))
                          : s.spendingShortDues,
                      value: '−${hidden(shortfall.duesMinor)} $symbol',
                    ),
                  for (final due in shown)
                    _Part(
                      label: sameDay
                          ? _name(s, due)
                          : s.spendDueLine(_name(s, due), day(due.dueOn)),
                      value: hidden(due.amountMinor),
                    ),
                  if (rest > 0)
                    _Part(
                      label: s.spendingShortMore(rest),
                      value: hidden(
                        largest
                            .skip(_maxDues)
                            .fold(
                              BigInt.zero,
                              (sum, due) => sum + due.amountMinor,
                            ),
                      ),
                    ),
                  if (shortfall.dailyMinor > BigInt.zero) ...[
                    _Line(
                      label: s.spendingShortDaily,
                      value: '−${number(shortfall.dailyMinor)} $symbol',
                    ),
                    _Part(
                      label: shortfall.days == pace.daysLeft
                          ? s.spendingShortDailyLeft(
                              number(pace.dailyRegularMinor),
                              shortfall.days,
                            )
                          : s.spendPerDayFormula(
                              number(pace.dailyRegularMinor),
                              shortfall.days,
                            ),
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Divider(height: 1, color: c.borderDefault),
                  ),
                  _Line(
                    label: s.spendingShortTotal,
                    value: '${hidden(shortfall.amountMinor)} $symbol',
                    total: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: FreevaSpace.s3),
          Row(
            children: [
              if (dues.isNotEmpty) ...[
                Expanded(
                  child: FreevaButton(
                    label: s.spendingShortCalendar,
                    size: FreevaButtonSize.s,
                    expand: true,
                    onPressed: () => context.push('/me/calendar'),
                  ),
                ),
                const SizedBox(width: FreevaSpace.s2),
              ],
              Expanded(
                child: FreevaButton(
                  label: s.spendingShortAddIncome,
                  variant: FreevaButtonVariant.secondary,
                  size: FreevaButtonSize.s,
                  expand: true,
                  onPressed: () =>
                      context.push('/me/recurring/new?type=income'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _name(S s, PaceDue due) =>
      due.name.isEmpty ? s.homeUpcomingRecurring : due.name;

  /// The first day without money against the next due date after it.
  String _reason(S s, List<PaceDue> dues, String Function(DateTime) day) {
    final out = pace.runsOutOn ?? shortfall.on;
    final next = dues.where((due) => !due.dueOn.isBefore(out)).firstOrNull;
    if (next == null) return s.spendingShortFrom(day(out));
    return next.dueOn == out
        ? s.spendingShortOn(day(out))
        : s.spendingShortBefore(day(out), day(next.dueOn));
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.total = false});

  final String label;
  final String value;
  final bool total;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = FreevaTypography.bodyM.copyWith(height: 22 / 14);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: total
                  ? style.copyWith(
                      fontWeight: FontWeight.w600,
                      color: c.statusDanger,
                    )
                  : style.copyWith(color: c.textSecondary),
            ),
          ),
          const SizedBox(width: FreevaSpace.s3),
          Text(
            value,
            style: style.copyWith(
              fontWeight: FontWeight.w600,
              color: total ? c.statusDanger : c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// One indented item under a line: a due, or how a figure was multiplied.
class _Part extends StatelessWidget {
  const _Part({required this.label, this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final style = FreevaTypography.bodyS.copyWith(
      color: context.colors.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 12, top: 4, bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style)),
          if (value != null) ...[
            const SizedBox(width: FreevaSpace.s3),
            Text(value!, style: style),
          ],
        ],
      ),
    );
  }
}
