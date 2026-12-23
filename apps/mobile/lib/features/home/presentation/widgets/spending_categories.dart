import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/lucide_icons.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/group_more_row.dart';
import '../../../../core/widgets/money_display.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../../budgets/domain/budget.dart';
import '../../../categories/domain/finance_category.dart';
import '../../../categories/presentation/widgets/category_icon_tile.dart';
import '../../../reports/domain/category_detail.dart';
import '../../../reports/domain/report.dart';
import '../../../reports/domain/report_breakdown.dart';

/// Board MgSpend, "Theo danh mục": the four largest categories. One with its
/// own limit shows a bar against it, the others their share of the month.
class SpendingCategories extends StatelessWidget {
  const SpendingCategories({
    required this.report,
    required this.breakdown,
    required this.categories,
    required this.limits,
    required this.currency,
    required this.digits,
    super.key,
  });

  static const _shown = 4;

  final CashflowReport report;

  /// Every spending category of the month, largest first.
  final Breakdown breakdown;
  final List<FinanceCategory> categories;
  final List<BudgetCategoryLine> limits;
  final String currency;
  final int digits;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final slices = breakdown.slices;
    return FreevaCard(
      list: true,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, slice) in slices.take(_shown).indexed) ...[
            if (i > 0) Divider(height: 1, color: c.borderDivider),
            _Row(
              name: slice.name ?? s.reportOther,
              iconToken: categories
                  .where((item) => item.id == slice.id)
                  .firstOrNull
                  ?.iconToken,
              minor: slice.minor,
              percent: slice.percent,
              limit: limits
                  .where((line) => line.categoryId == slice.id)
                  .firstOrNull,
              currency: currency,
              digits: digits,
              onTap: () => context.push(
                '/reports/category',
                extra: CategoryDetailArgs(
                  report: report,
                  currency: currency,
                  digits: digits,
                  kind: BreakdownKind.expense,
                  slice: slice,
                ),
              ),
            ),
          ],
          if (slices.length > _shown)
            GroupMoreRow(
              label: s.spendingAllCategories(slices.length),
              onTap: () => context.push(
                '/reports/breakdown',
                extra: BreakdownPageArgs(
                  report: report,
                  currency: currency,
                  digits: digits,
                  kind: BreakdownKind.expense,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.name,
    required this.iconToken,
    required this.minor,
    required this.percent,
    required this.limit,
    required this.currency,
    required this.digits,
    required this.onTap,
  });

  final String name;
  final String? iconToken;
  final BigInt minor;
  final int percent;
  final BudgetCategoryLine? limit;
  final String currency;
  final int digits;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final line = limit;
    return Semantics(
      button: true,
      container: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: FreevaSpace.s4,
              vertical: 10,
            ),
            child: Row(
              children: [
                CategoryIconTile(
                  iconToken: iconToken,
                  colorToken: null,
                  size: 32,
                ),
                const SizedBox(width: FreevaSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FreevaTypography.body.copyWith(
                                fontWeight: FontWeight.w500,
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: FreevaSpace.s2),
                          MoneyDisplay(
                            minor: minor,
                            currency: currency,
                            minorDigits: digits,
                            sensitive: false,
                            showCurrency: false,
                            style: FreevaTypography.titleM,
                          ),
                        ],
                      ),
                      if (line != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: FreevaProgressBar(
                            value: line.percentBps / 10000,
                            height: 6,
                            color: _color(c, line),
                          ),
                        ),
                      Text(
                        line == null
                            ? s.spendingOfTotal(
                                percent == 0 && minor > BigInt.zero
                                    ? '<1'
                                    : '$percent',
                              )
                            : s.spendingOfLimit(
                                '${(line.percentBps / 100).round()}',
                                formatMoneyText(
                                  line.limitMinor,
                                  digits,
                                  locale,
                                ),
                              ),
                        style: FreevaTypography.label.copyWith(
                          fontWeight: FontWeight.w400,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: FreevaSpace.s3),
                Icon(
                  LucideIcons.chevronRight,
                  size: FreevaSize.iconXs,
                  color: c.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Color _color(FreevaColors c, BudgetCategoryLine line) =>
      switch (line.percentBps) {
        > 10000 => c.statusDanger,
        >= 8000 => FreevaPrimitive.amber500,
        _ => c.roleProgress,
      };
}
