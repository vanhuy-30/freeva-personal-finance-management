import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/balances_hidden_scope.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/money_display.dart';
import '../../../budgets/domain/budget.dart';
import '../../../budgets/presentation/widgets/pace_labels.dart';
import 'glance_painters.dart';
import 'glance_tile.dart';

/// Wide tile: budget ring with a "today" dot, what is left, a daily amount
/// and "Đã chi … / …". Without a budget: this month's spending and "Đặt
/// ngân sách".
class MonthTile extends StatelessWidget {
  const MonthTile({
    required this.monthLabel,
    required this.spentMinor,
    required this.currency,
    required this.digits,
    required this.today,
    required this.periodFrom,
    required this.periodTo,
    this.budget,
    this.pace,
    super.key,
  });

  final String monthLabel;

  /// This month's spending in the main currency.
  final BigInt spentMinor;
  final String currency;
  final int digits;
  final DateTime today;
  final DateTime periodFrom;
  final DateTime periodTo;
  final BudgetSummary? budget;

  /// The server's verdict on this month; the tile works nothing out itself.
  final Pace? pace;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    String money(BigInt v) => formatMoneyText(v, digits, locale);
    final b = budget;
    final p = pace;
    final total = periodTo.difference(periodFrom).inDays + 1;
    final passed = today.difference(periodFrom).inDays + 1;
    final label = p?.label;
    final remaining = p?.remainingMinor ?? b?.remainingMinor;
    final over = remaining != null && remaining < BigInt.zero;
    final usedBps = p?.usedBps ?? b?.percentBps;
    final percent = b == null || usedBps == null
        ? null
        : (usedBps / 100).round();
    final title = b == null
        ? s.homeExpenseMonth(monthLabel)
        : s.homeMonthSpent(monthLabel);
    final big = b == null ? spentMinor : p?.spentMinor ?? b.spentMinor;
    final perDay = p?.perDayMinor;
    final shortfall = p?.expectedShortfall?.amountMinor;
    final forecast = p == null ? null : paceForecastLine(s, p);
    final note = glanceNote(context);
    return GlanceTile(
      minHeight: 0,
      padding: const EdgeInsets.all(FreevaSpace.s4),
      semanticsLabel: '$title ${money(big)}',
      onTap: () => context.push('/spending'),
      child: Row(
        children: [
          // 72 on 320 pt screens so the text column keeps its tag.
          ProgressRing(
            size: context.isCompactScreen ? 72 : 88,
            stroke: context.isCompactScreen ? 8 : 9,
            value: b?.ratio ?? 0,
            color: b == null || label == null
                ? c.roleProgress
                : paceColors(context, label).$2,
            track: c.bgTrack,
            marker: b == null ? null : (passed / total).clamp(0, 1).toDouble(),
            markerColor: c.textPrimary,
            markerBorder: c.cardBg,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  percent == null ? '–' : '$percent%',
                  style: FreevaTypography.titleM.copyWith(
                    fontSize: 18,
                    height: 1.1,
                    color: c.textPrimary,
                  ),
                ),
                if (percent != null)
                  Text(
                    s.homeMonthUsed,
                    style: note.copyWith(fontSize: 11, height: 1.2),
                  ),
              ],
            ),
          ),
          const SizedBox(width: FreevaSpace.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title left, tag right; the tag drops under the title
                // when both do not fit (320 pt, large text).
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: FreevaSpace.s2,
                    runSpacing: FreevaSpace.s1,
                    children: [
                      Text(
                        title,
                        style: FreevaTypography.bodyS.copyWith(
                          fontWeight: FontWeight.w500,
                          height: 1.2,
                          color: c.textSecondary,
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
                const SizedBox(height: FreevaSpace.s1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: MoneyDisplay(
                    minor: big,
                    currency: currency,
                    minorDigits: digits,
                    sensitive: false,
                    style: FreevaTypography.headline.copyWith(
                      letterSpacing: -0.5,
                      color: c.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    semanticsLabel: '$title ${money(big)}',
                  ),
                ),
                const SizedBox(height: FreevaSpace.s1),
                if (b == null)
                  Text(
                    s.homeMonthSeeCategories,
                    style: note.copyWith(
                      fontWeight: FontWeight.w600,
                      color: c.textLink,
                    ),
                  )
                else
                  Text(
                    over
                        ? s.homeMonthOverLine(money(remaining.abs()))
                        : s.homeMonthLeftLine(money(remaining!)),
                    style: note.copyWith(
                      fontWeight: FontWeight.w600,
                      color: over ? c.statusDanger : c.textPrimary,
                    ),
                  ),
                for (final (line, color) in [
                  if (shortfall != null)
                    (
                      s.spendingShortAmount(
                        maskMoney(context, money(shortfall)),
                      ),
                      c.statusDanger,
                    )
                  else if (b != null && perDay != null && perDay > BigInt.zero)
                    (s.homeMonthPerDay(money(perDay)), null),
                  if (b != null && forecast != null) (forecast, null),
                ]) ...[
                  const SizedBox(height: FreevaSpace.s1),
                  Text(line, style: note.copyWith(color: color)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
