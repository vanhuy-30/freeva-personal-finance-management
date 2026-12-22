import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/router/nav_back.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/freeva_top_bar.dart';
import '../../../../core/widgets/money_display.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../../../core/widgets/settings_group.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../budgets/domain/budget.dart';
import '../../../budgets/presentation/widgets/budget_progress_card.dart';
import '../../../reports/domain/report_breakdown.dart';
import '../../domain/overview.dart';
import '../../domain/overview_summary.dart';
import '../viewmodels/home_view_model.dart';
import '../widgets/glance_tile.dart';

/// Opened from the month tile on Overview: what was spent this fiscal month,
/// by category. With a budget it also shows what is left, the daily amount
/// and each category's share of the budget, plus the way into the budget;
/// without one it suggests making one.
class MonthSpendingPage extends StatefulWidget {
  const MonthSpendingPage({super.key});

  @override
  State<MonthSpendingPage> createState() => _MonthSpendingPageState();
}

class _MonthSpendingPageState extends State<MonthSpendingPage> {
  late final HomeViewModel model = getIt<HomeViewModel>();

  @override
  void initState() {
    super.initState();
    if (model.data == null && model.status != HomeStatus.loading) {
      Future.microtask(model.load);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final margin = context.screenMargin;
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) {
        final data = model.data;
        final locale = Localizations.localeOf(context).toString();
        final from = data == null
            ? null
            : DateTime.parse(data.month.period.from);
        return Scaffold(
          appBar: FreevaTopBar(
            title: from == null
                ? s.budgetTitle
                : s.spendingTitle(
                    DateFormat(s.homeMonthPattern, locale).format(from),
                  ),
            onLeading: () => context.popOrGo('/'),
          ),
          body: RefreshIndicator(
            onRefresh: model.load,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                margin,
                FreevaSpace.s2,
                margin,
                FreevaSpace.s8,
              ),
              children: data == null
                  ? const [
                      SkeletonBox(height: 150),
                      SizedBox(height: FreevaSpace.s4),
                      SkeletonBox(height: 220),
                    ]
                  : _body(context, data),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _body(BuildContext context, OverviewData data) {
    final s = S.of(context);
    final locale = Localizations.localeOf(context).toString();
    final main = balanceSummary(data, model.currency).main.currency;
    final digits = data.digitsOf(main);
    String money(BigInt v) => formatMoneyText(v, digits, locale);
    final spent = monthFlow(data.month, main).expense;
    final period = data.month.period;
    final from = DateTime.parse(period.from);
    final to = DateTime.parse(period.to);
    final today = DateTime(
      data.loadedAt.year,
      data.loadedAt.month,
      data.loadedAt.day,
    );
    final total = to.difference(from).inDays + 1;
    final passed = (today.difference(from).inDays + 1).clamp(1, total);
    final daysLeft = total - passed + 1;
    final found = data.budget;
    final budget = found != null && found.currencyCode == main ? found : null;
    final breakdown = reportBreakdown(
      data.month,
      main,
      BreakdownKind.expense,
      top: 1000,
    );
    const gap = SizedBox(height: FreevaSpace.s4);
    return [
      _SummaryCard(
        spent: spent,
        budget: budget,
        daysLeft: daysLeft,
        elapsed: passed / total,
        currency: main,
        digits: digits,
      ),
      gap,
      if (breakdown.slices.isEmpty)
        _Note(title: s.spendingEmpty)
      else ...[
        SectionHeader(s.spendingByCategory),
        FreevaCard(
          list: true,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, slice) in breakdown.slices.indexed) ...[
                if (i > 0)
                  Divider(height: 1, color: context.colors.borderDivider),
                _CategoryRow(
                  name: slice.name ?? s.reportOther,
                  minor: slice.minor,
                  count: slice.transactionCount,
                  share: budget == null
                      ? _share(slice.minor, breakdown.total)
                      : _share(slice.minor, budget.limitMinor),
                  ofBudget: budget != null,
                  ratio: _ratio(
                    slice.minor,
                    budget?.limitMinor ?? breakdown.total,
                  ),
                  money: money(slice.minor),
                  symbol: MoneyDisplay.symbolFor(main),
                ),
              ],
            ],
          ),
        ),
      ],
      gap,
      if (budget == null)
        _SuggestCard(onTap: () => context.push('/budgets?on=${period.from}'))
      else
        FreevaButton(
          label: s.spendingOpenBudget,
          variant: FreevaButtonVariant.secondary,
          size: FreevaButtonSize.l,
          expand: true,
          onPressed: () => context.push('/budgets?on=${period.from}'),
        ),
    ];
  }

  /// "12" or "<1" (a share of a budget or of the month's spending).
  static String _share(BigInt part, BigInt whole) {
    if (whole <= BigInt.zero) return '0';
    final value = part * BigInt.from(100) ~/ whole;
    if (value == BigInt.zero && part > BigInt.zero) return '<1';
    return value.toString();
  }

  static double _ratio(BigInt part, BigInt whole) => whole <= BigInt.zero
      ? 0
      : (part * BigInt.from(10000) ~/ whole).toInt() / 10000;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.spent,
    required this.budget,
    required this.daysLeft,
    required this.elapsed,
    required this.currency,
    required this.digits,
  });

  final BigInt spent;
  final BudgetSummary? budget;
  final int daysLeft;
  final double elapsed;
  final String currency;
  final int digits;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final symbol = MoneyDisplay.symbolFor(currency);
    String money(BigInt v) => '${formatMoneyText(v, digits, locale)} $symbol';
    final b = budget;
    final remaining = b?.remainingMinor;
    final over = remaining != null && remaining < BigInt.zero;
    Widget stat(String label, String value, {Color? color}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: FreevaTypography.label.copyWith(
              fontWeight: FontWeight.w400,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: FreevaTypography.bodyM.copyWith(
                fontWeight: FontWeight.w600,
                color: color ?? c.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
    return FreevaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.spendingSpent,
                  style: FreevaTypography.bodyS.copyWith(
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
                  ),
                ),
              ),
              if (b != null)
                GlanceTag(
                  text: budgetStatusLabel(s, b.status),
                  bg: _tagBg(context, b.status),
                  fg: budgetStatusColor(context, b.status),
                ),
            ],
          ),
          const SizedBox(height: FreevaSpace.s1),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              money(spent),
              style: FreevaTypography.headline.copyWith(
                letterSpacing: -0.5,
                color: c.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (b != null) ...[
            const SizedBox(height: FreevaSpace.s3),
            FreevaProgressBar(
              value: b.ratio,
              color: budgetStatusColor(context, b.status),
            ),
            const SizedBox(height: FreevaSpace.s2),
            Text(
              '${s.spendingOfBudget('${(b.percentBps / 100).round()}')} · '
              '${s.budgetHomeLine(money(b.spentMinor), money(b.limitMinor))}',
              style: FreevaTypography.label.copyWith(
                fontWeight: FontWeight.w400,
                color: c.textSecondary,
              ),
            ),
            const SizedBox(height: FreevaSpace.s4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                stat(
                  over ? s.spendingOverBy : s.spendingLeft,
                  money(remaining!.abs()),
                  color: over ? c.statusDanger : null,
                ),
                if (!over && daysLeft > 0)
                  stat(
                    s.spendingPerDay,
                    money(remaining ~/ BigInt.from(daysLeft)),
                  ),
                stat(s.spendingDaysLeft, '$daysLeft'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static Color _tagBg(BuildContext context, BudgetStatus status) =>
      switch (status) {
        BudgetStatus.healthy => context.colors.statusSuccessBg,
        BudgetStatus.warning => context.colors.statusWarningBg,
        _ => context.colors.statusDangerBg,
      };
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.name,
    required this.minor,
    required this.count,
    required this.share,
    required this.ofBudget,
    required this.ratio,
    required this.money,
    required this.symbol,
  });

  final String name;
  final BigInt minor;
  final int count;
  final String share;
  final bool ofBudget;
  final double ratio;
  final String money;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final note = FreevaTypography.label.copyWith(
      fontWeight: FontWeight.w400,
      color: c.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: FreevaSpace.s4,
        vertical: 14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: FreevaTypography.bodyM.copyWith(
                    fontWeight: FontWeight.w500,
                    color: c.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: FreevaSpace.s2),
              Text(
                '$money $symbol',
                style: FreevaTypography.bodyM.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: FreevaSpace.s2),
          FreevaProgressBar(value: ratio, height: 6, color: c.roleProgress),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  count > 0 ? s.spendingTransactions(count) : '',
                  style: note,
                ),
              ),
              Text(
                ofBudget ? s.spendingOfBudget(share) : s.spendingOfTotal(share),
                style: note,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SuggestCard extends StatelessWidget {
  const _SuggestCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    return FreevaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.spendingNoBudgetTitle,
            style: FreevaTypography.bodyM.copyWith(
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: FreevaSpace.s1),
          Text(
            s.spendingNoBudgetBody,
            style: FreevaTypography.bodyS.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: FreevaSpace.s4),
          FreevaButton(
            label: s.spendingMakeBudget,
            size: FreevaButtonSize.l,
            expand: true,
            onPressed: onTap,
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => FreevaCard(
    child: Text(
      title,
      textAlign: TextAlign.center,
      style: FreevaTypography.bodyM.copyWith(
        color: context.colors.textSecondary,
      ),
    ),
  );
}
