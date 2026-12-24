import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/router/nav_back.dart';
import '../../../../core/router/top_location.dart';
import '../../../../core/theme/lucide_icons.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/freeva_top_bar.dart';
import '../../../../core/widgets/settings_group.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/total_card.dart';
import '../../../insights/presentation/viewmodels/insights_view_model.dart';
import '../../../insights/presentation/widgets/insight_highlights.dart';
import '../../../insights/presentation/widgets/insights_sheet.dart';
import '../../../reports/domain/report_breakdown.dart';
import '../../../spend_forecast/presentation/viewmodels/spend_forecast_view_model.dart';
import '../../domain/overview.dart';
import '../../domain/overview_summary.dart';
import '../viewmodels/home_view_model.dart';
import '../widgets/spending_categories.dart';
import '../widgets/spending_shortfall_card.dart';
import '../widgets/spending_summary_card.dart';

/// Chi tiêu tháng (boards MgSpend, MgSpendOut, MgSpendNone): how this fiscal
/// month's spending is going. Whether the money lasts, what was spent against
/// the budget and where it is heading, what stands out, and by category.
class MonthSpendingPage extends StatefulWidget {
  const MonthSpendingPage({this.openNotes = false, super.key});

  /// Opens the "Đáng chú ý" sheet once the insights are there.
  final bool openNotes;

  @override
  State<MonthSpendingPage> createState() => _MonthSpendingPageState();
}

class _MonthSpendingPageState extends State<MonthSpendingPage> {
  late final HomeViewModel model = getIt<HomeViewModel>();
  late final InsightsViewModel _insights = getIt<InsightsViewModel>();
  late final SpendForecastViewModel _forecast = getIt<SpendForecastViewModel>();
  GoRouter? _router;

  /// Where this screen sits, and what is on top now.
  String? _own;
  String? _path;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      // Always fresh, and together: the budget and shortfall come with the
      // overview, the chart with the forecast, and they must agree.
      if (model.status != HomeStatus.loading) model.load();
      _forecast.load();
      _loadInsights();
    });
  }

  Future<void> _loadInsights() async {
    final loading = _insights.load();
    // Tổng quan usually loaded them already.
    if (_insights.items.isEmpty) await loading;
    if (!widget.openNotes || !mounted || _insights.items.isEmpty) return;
    await showInsightsSheet(context, _insights);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.maybeOf(context);
    if (router == _router) return;
    _router?.routerDelegate.removeListener(_routeChanged);
    _router = router?..routerDelegate.addListener(_routeChanged);
    _own = _path = router == null ? null : topLocation(router);
  }

  /// Coming back from the budget, a bill, a new income or a category reloads,
  /// like Tổng quan and Báo cáo.
  void _routeChanged() {
    final path = topLocation(_router!);
    if (path == _own && _path != _own) _refresh();
    _path = path;
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_routeChanged);
    super.dispose();
  }

  Future<void> _refresh() =>
      Future.wait([model.load(), _insights.load(), _forecast.load()]);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final margin = context.screenMargin;
    return ListenableBuilder(
      listenable: Listenable.merge([model, _insights, _forecast]),
      builder: (context, _) {
        final data = model.data;
        final month = data == null ? null : _month(context, data);
        return Scaffold(
          appBar: FreevaTopBar(
            title: month == null ? s.budgetTitle : s.spendingTitle(month),
            onLeading: () => context.popOrGo('/'),
          ),
          body: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              // Board: 14 between the header row and the first block.
              padding: EdgeInsets.fromLTRB(margin, 6, margin, FreevaSpace.s8),
              children: data == null
                  ? const [
                      SkeletonBox(height: 360, radius: FreevaRadius.xl),
                      SizedBox(height: FreevaSpace.s4),
                      SkeletonBox(height: 220, radius: FreevaRadius.lg),
                    ]
                  : _body(context, data, month!),
            ),
          ),
        );
      },
    );
  }

  static String _month(BuildContext context, OverviewData data) => DateFormat(
    S.of(context).homeMonthPattern,
    Localizations.localeOf(context).toString(),
  ).format(DateTime.parse(data.month.period.from));

  List<Widget> _body(BuildContext context, OverviewData data, String month) {
    final s = S.of(context);
    final main = balanceSummary(data, model.currency).main.currency;
    final digits = data.digitsOf(main);
    final spent = monthFlow(data.month, main).expense;
    final from = data.month.period.from;
    final found = data.budget;
    final budget = found != null && found.currencyCode == main ? found : null;
    final pace = data.pace?.currencyCode == main ? data.pace : null;
    final shortfall = pace?.expectedShortfall;
    final forecast = _forecast.currencyCode == main ? _forecast.forecast : null;
    final breakdown = reportBreakdown(
      data.month,
      main,
      BreakdownKind.expense,
      top: 1000,
    );
    const gap = SizedBox(height: 14);
    void openBudget() => context.push('/budgets?on=$from');
    return [
      if (pace != null && shortfall != null) ...[
        SpendingShortfallCard(
          pace: pace,
          shortfall: shortfall,
          month: month,
          digits: digits,
        ),
        gap,
      ],
      SpendingSummaryCard(
        spent: budget == null || pace == null ? spent : pace.spentMinor,
        budget: budget,
        pace: pace,
        forecast: forecast,
        period: _forecast.period,
        forecastLoading: !_forecast.loaded && _forecast.failure == null,
        currency: main,
        digits: digits,
        showLabel: shortfall == null,
        onChangeRule: (id) => context.push('/me/recurring/$id'),
      ),
      if (budget == null) ...[gap, _SuggestCard(onTap: openBudget)],
      if (_insights.items.isNotEmpty) ...[
        SectionHeader(s.insightsEyebrow),
        InsightHighlights(model: _insights),
      ],
      if (breakdown.slices.isEmpty) ...[
        gap,
        _Note(title: s.spendingEmpty),
      ] else ...[
        SectionHeader(s.spendingByCategory),
        SpendingCategories(
          report: data.month,
          breakdown: breakdown,
          categories: data.categories,
          limits: budget?.categories ?? const [],
          currency: main,
          digits: digits,
        ),
      ],
      if (budget != null) ...[
        const SizedBox(height: FreevaSpace.s4),
        FreevaButton(
          label: s.spendingEditBudget,
          icon: LucideIcons.pencilLine,
          variant: FreevaButtonVariant.secondary,
          size: FreevaButtonSize.l,
          expand: true,
          onPressed: openBudget,
        ),
      ],
    ];
  }
}

class _SuggestCard extends StatelessWidget {
  const _SuggestCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    return Container(
      decoration: totalCardDecoration(c),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.spendingNoBudgetTitle,
            style: FreevaTypography.titleM.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: FreevaSpace.s1),
          Text(
            s.spendingNoBudgetBody,
            style: FreevaTypography.bodyM.copyWith(color: c.textSecondary),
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
