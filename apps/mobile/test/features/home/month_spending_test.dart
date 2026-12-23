import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/widgets/balances_hidden_scope.dart';
import 'package:mobile/core/widgets/progress_bar.dart';
import 'package:mobile/features/budgets/domain/budget.dart';
import 'package:mobile/features/home/presentation/pages/month_spending_page.dart';
import 'package:mobile/features/insights/domain/insight.dart';
import 'package:mobile/features/insights/presentation/viewmodels/insights_view_model.dart';
import 'package:mobile/features/reports/domain/category_detail.dart';
import 'package:mobile/features/reports/domain/report.dart';
import 'package:mobile/features/spend_forecast/domain/spending_forecast.dart';
import 'package:mobile/features/spend_forecast/presentation/viewmodels/spend_forecast_view_model.dart';
import 'package:mobile/features/spend_forecast/presentation/widgets/spend_forecast_chart.dart';

import '../../core/widgets/widget_test_app.dart' show loadTestFonts;
import '../insights/insights_fakes.dart';
import '../spend_forecast/spend_forecast_fakes.dart'
    show StubSpendForecastViewModel;
import 'fixtures.dart';
import 'home_fakes.dart';
import 'home_test_app.dart';

// Boards MgSpend, MgSpendNotes, MgSpendOut, MgSpendNone: 11,4 of 21 million
// spent on 10/11. Goldens render on macOS only.
List<CashflowCategoryRow> _rows() => [
  for (final (id, name, minor) in [
    ('home', 'Nhà ở', 6000000),
    ('food', 'Ăn uống', 2160000),
    ('gift', 'Mua sắm', 1800000),
    ('coffee', 'Hóa đơn', 850000),
    ('bus', 'Di chuyển', 400000),
    ('fun', 'Giải trí', 190000),
  ])
    CashflowCategoryRow(
      categoryId: id,
      parentId: null,
      currency: 'VND',
      incomeMinor: BigInt.zero,
      expenseMinor: b(-minor),
      transactionCount: 2,
      name: name,
    ),
];

BudgetCategoryLine _limit(String id, int limit, int spent) =>
    BudgetCategoryLine(
      categoryId: id,
      limitMinor: b(limit),
      spentMinor: b(spent),
      remainingMinor: b(limit - spent),
      percentBps: spent * 10000 ~/ limit,
      status: BudgetStatus.healthy,
    );

BudgetSummary _budget({int spent = 11400000}) => budgetOf(
  21000000,
  spent,
  categories: [
    _limit('food', 5000000, 2160000),
    _limit('gift', 2000000, 1800000),
  ],
);

SpendingForecast _forecast({bool budget = true, bool ready = true}) =>
    SpendingForecast(
      status: ready ? SpendForecastStatus.ok : SpendForecastStatus.insufficient,
      daysElapsed: 10,
      daysInPeriod: 30,
      spentMinor: b(11400000),
      forecastMinor: ready ? b(18000000) : null,
      dailyAverageMinor: b(330000),
      budgetLimitMinor: budget ? b(21000000) : null,
      overBudgetMinor: null,
      dailyAllowanceMinor: null,
      previousMonthMinor: b(17200000),
      cumulative: [
        for (final (i, value) in [
          6310,
          6650,
          6970,
          7310,
          8500,
          8820,
          9140,
          10720,
          11080,
          11400,
        ].indexed)
          SpendPoint(
            date: '2026-11-${(i + 1).toString().padLeft(2, '0')}',
            spentMinor: b(value * 1000),
          ),
      ],
      topCategories: const [],
    );

PaceDue _due(
  String name,
  int amount, {
  int day = 25,
  PaceDueKind kind = PaceDueKind.loan,
}) => PaceDue(
  dueOn: DateTime(2026, 11, day),
  amountMinor: b(amount),
  kind: kind,
  name: name,
);

Pace _pace({
  int spent = 11400000,
  int perDay = 480000,
  PaceLabel? label = PaceLabel.onTrack,
  List<PaceExcluded> excluded = const [],
}) => paceOf(
  limit: 21000000,
  spent: spent,
  forecast: 18000000,
  perDay: perDay,
  label: label,
  excluded: excluded,
  dues: const [],
);

Pace _short({
  List<PaceDue>? dues,
  int duesTotal = 3200000,
  int income = 0,
  int days = 20,
  DateTime? on,
  DateTime? runsOut,
}) => paceOf(
  limit: 21000000,
  spent: 11400000,
  forecast: 18000000,
  perDay: 0,
  label: PaceLabel.short,
  shortfall: 1200000,
  wallet: 2000000,
  runsOut: runsOut ?? DateTime(2026, 11, 17),
  dues:
      dues ??
      [
        _due('Thẻ chính', 500000, kind: PaceDueKind.card),
        _due('Khoản vay', 2700000),
      ],
  expected: ExpectedShortfall(
    on: on ?? DateTime(2026, 11, 30),
    amountMinor: b(duesTotal + 330000 * days - 2000000 - income),
    duesMinor: b(duesTotal),
    incomeMinor: b(income),
    dailyMinor: b(330000 * days),
    days: days,
  ),
);

StubHomeViewModel _home({
  BudgetSummary? budget,
  Pace? pace,
  List<CashflowCategoryRow>? rows,
}) => StubHomeViewModel(
  data: overview(
    flow: month(
      from: '2026-11-01',
      to: '2026-11-30',
      expense: rows == null ? 11400000 : 0,
      rows: rows ?? _rows(),
    ),
    budget: budget,
    pace: pace,
    loadedAt: DateTime(2026, 11, 10, 9),
  ),
);

void main() {
  setUpAll(loadTestFonts);
  tearDown(() => getIt.reset());

  /// Where each push went, with its `extra`.
  final opened = <(String, Object?)>[];
  setUp(opened.clear);

  Future<void> pump(
    WidgetTester tester,
    StubHomeViewModel model, {
    SpendForecastViewModel? forecast,
    List<Insight>? insights,
    bool openNotes = false,
    bool hidden = false,
    bool dark = false,
    Size size = const Size(390, 1160),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = (await homeApp(model, dark: dark)) as MaterialApp;
    getIt
      ..registerSingleton<InsightsViewModel>(
        StubInsightsViewModel(items: insights),
      )
      ..registerSingleton<SpendForecastViewModel>(
        forecast ?? StubSpendForecastViewModel(forecast: _forecast()),
      );
    Widget other(BuildContext context, GoRouterState state) {
      opened.add((state.uri.toString(), state.extra));
      return const Scaffold();
    }

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => BalancesHiddenScope(
            hidden: hidden,
            child: MonthSpendingPage(openNotes: openNotes),
          ),
        ),
        for (final path in [
          '/budgets',
          '/reports',
          '/reports/category',
          '/reports/breakdown',
          '/me/calendar',
          '/me/auto-suggest',
          '/me/recurring/:id',
        ])
          GoRoute(path: path, builder: other),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: app.theme,
        locale: app.locale,
        localizationsDelegates: app.localizationsDelegates,
        supportedLocales: app.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> golden(String name) async {
    if (!Platform.isMacOS) return;
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  final tuition = PaceExcluded(
    name: 'Học phí',
    amountMinor: b(6230000),
    date: DateTime(2026, 11, 15),
    ruleId: 'rule-1',
  );

  testWidgets('with a budget: what is left, the chart, notes and limits', (
    tester,
  ) async {
    await pump(
      tester,
      _home(
        budget: _budget(),
        pace: _pace(excluded: [tuition]),
      ),
    );
    expect(find.text('Chi tiêu tháng 11'), findsOneWidget);
    expect(find.text('Đúng nhịp'), findsOneWidget);
    expect(find.text('54% ngân sách 21.000.000 ₫'), findsOneWidget);
    expect(find.text('Ngân sách còn'), findsOneWidget);
    expect(find.text('9.600.000 ₫'), findsOneWidget);
    expect(find.text('480.000 ₫'), findsOneWidget);
    expect(find.text('theo tiền trong ví'), findsNothing);
    expect(find.text('Dự báo 18tr'), findsOneWidget);
    expect(find.text('Không tính Học phí 6.230.000 ₫'), findsOneWidget);
    expect(
      find.text('Ăn uống tăng 35% so với cùng kỳ tháng trước'),
      findsOneWidget,
    );
    expect(find.text('Xem cả 4'), findsOneWidget);
    expect(find.text('53% tổng chi'), findsOneWidget);
    expect(find.text('43% hạn mức 5.000.000'), findsOneWidget);
    expect(find.text('90% hạn mức 2.000.000'), findsOneWidget);
    expect(find.text('Di chuyển'), findsNothing);
    expect(find.text('Lập ngân sách'), findsNothing);
    await golden('month_spending_budget');

    await tap(tester, 'Xem cả 6 danh mục');
    expect(opened.last.$1, '/reports/breakdown');
    expect(opened.last.$2, isA<BreakdownPageArgs>());
  });

  testWidgets('dark', (tester) async {
    await pump(
      tester,
      _home(budget: _budget(), pace: _short()),
      dark: true,
      size: const Size(390, 1560),
    );
    await golden('month_spending_short_dark');
  });

  testWidgets('a category, a rule and the budget open from their row', (
    tester,
  ) async {
    await pump(
      tester,
      _home(
        budget: _budget(),
        pace: _pace(excluded: [tuition]),
      ),
    );
    await tap(tester, 'Nhà ở');
    expect((opened.last.$2! as CategoryDetailArgs).slice.id, 'home');
    tester.element(find.byType(Scaffold).last).pop();
    await tester.pumpAndSettle();
    await tap(tester, 'Đổi');
    expect(opened.last.$1, '/me/recurring/rule-1');
    tester.element(find.byType(Scaffold).last).pop();
    await tester.pumpAndSettle();
    await tap(tester, 'Sửa ngân sách');
    expect(opened.last.$1, '/budgets?on=2026-11-01');
  });

  testWidgets('all insights open in a sheet, which leads to their settings', (
    tester,
  ) async {
    await pump(tester, _home(budget: _budget(), pace: _pace()));
    await tap(tester, 'Xem cả 4');
    expect(
      find.text('Khoản 1.250.000 ở Điện máy Xanh cao gấp 3 lần mức thường'),
      findsOneWidget,
    );
    expect(find.textContaining('Tính từ sổ'), findsNothing);
    await golden('month_spending_notes');
    await tester.tap(find.byTooltip('Cài đặt gợi ý'));
    await tester.pumpAndSettle();
    expect(opened.last.$1, '/me/auto-suggest');
  });

  testWidgets('coming back from the budget reloads', (tester) async {
    final model = _home(budget: _budget());
    await pump(tester, model);
    await tap(tester, 'Sửa ngân sách');
    expect(model.loads, 1);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(model.loads, 2);
  });

  testWidgets('reloads the overview too, so both halves agree', (tester) async {
    final model = _home(budget: _budget());
    await pump(tester, model);
    expect(model.loads, 1);
  });

  testWidgets('can open with the notes sheet on top', (tester) async {
    await pump(
      tester,
      _home(budget: _budget(), pace: _pace()),
      openNotes: true,
    );
    expect(find.byTooltip('Cài đặt gợi ý'), findsOneWidget);
  });

  testWidgets('no insights: the block is left out', (tester) async {
    await pump(
      tester,
      _home(budget: _budget(), pace: _pace()),
      insights: const [],
      openNotes: true,
    );
    expect(find.text('ĐÁNG CHÚ Ý'), findsNothing);
    expect(find.byTooltip('Cài đặt gợi ý'), findsNothing);
  });

  testWidgets('not enough money: how much, why and what to do', (tester) async {
    await pump(
      tester,
      _home(budget: _budget(), pace: _short()),
      size: const Size(390, 1560),
    );
    expect(find.text('Dự báo tháng 11'), findsOneWidget);
    expect(find.text('Sẽ thiếu khoảng 7.800.000 ₫'), findsOneWidget);
    expect(
      find.text(
        'Với mức chi hiện nay, ví sẽ hết tiền từ ngày 17/11, '
        'trước ngày đến hạn 25/11.',
      ),
      findsOneWidget,
    );
    expect(find.text('Phải trả 25/11'), findsOneWidget);
    expect(find.text('−3.200.000 ₫'), findsOneWidget);
    expect(find.text('−6.600.000 ₫'), findsOneWidget);
    expect(find.text('330.000 × 20 ngày còn lại'), findsOneWidget);
    // Said once: the summary card drops its tag.
    expect(find.text('Thiếu tiền'), findsNothing);
    expect(find.text('0 ₫'), findsOneWidget);
    await golden('month_spending_short');
    await tap(tester, 'Thêm thu');
    expect(opened.last.$1, '/me/recurring/new?type=income');
  });

  testWidgets('not enough money: income ahead, many dues on several days', (
    tester,
  ) async {
    await pump(
      tester,
      _home(
        budget: _budget(),
        pace: _short(
          on: DateTime(2026, 11, 27),
          runsOut: DateTime(2026, 11, 25),
          days: 17,
          income: 1000000,
          duesTotal: 6700000,
          dues: [
            _due('Internet', 200000, day: 12),
            _due('Điện', 500000, day: 20),
            _due('Thẻ chính', 1000000),
            _due('Khoản vay', 5000000),
            _due('Sau đó', 900000, day: 29),
          ],
        ),
      ),
      size: const Size(390, 1700),
    );
    expect(
      find.text(
        'Với mức chi hiện nay, ví sẽ không đủ tiền vào ngày đến hạn 25/11.',
      ),
      findsOneWidget,
    );
    expect(find.text('Sắp nhận'), findsOneWidget);
    expect(find.text('+1.000.000 ₫'), findsOneWidget);
    expect(find.text('Phải trả'), findsOneWidget);
    expect(find.text('Khoản vay · 25/11'), findsOneWidget);
    expect(find.text('Điện · 20/11'), findsOneWidget);
    expect(find.text('Còn 1 khoản khác'), findsOneWidget);
    expect(find.textContaining('Internet'), findsNothing);
    expect(find.textContaining('Sau đó'), findsNothing);
    expect(find.text('330.000 × 17 ngày'), findsOneWidget);
  });

  testWidgets('not enough money with nothing due: daily spending alone', (
    tester,
  ) async {
    await pump(
      tester,
      _home(
        budget: _budget(),
        pace: _short(dues: [], duesTotal: 0),
      ),
      size: const Size(390, 1560),
    );
    expect(find.text('Sẽ thiếu khoảng 4.600.000 ₫'), findsOneWidget);
    expect(
      find.text('Với mức chi hiện nay, ví sẽ hết tiền từ ngày 17/11.'),
      findsOneWidget,
    );
    expect(find.textContaining('Phải trả'), findsNothing);
    expect(find.text('Xem lịch trả'), findsNothing);
    expect(find.text('Thêm thu'), findsOneWidget);
  });

  testWidgets('hidden balances cover wallet money, not spending', (
    tester,
  ) async {
    await pump(
      tester,
      _home(budget: _budget(), pace: _short()),
      hidden: true,
      size: const Size(390, 1560),
    );
    expect(find.text('Sẽ thiếu khoảng •••••• ₫'), findsOneWidget);
    expect(find.text('2.000.000 ₫'), findsNothing);
    expect(find.text('−3.200.000 ₫'), findsNothing);
    expect(find.text('−6.600.000 ₫'), findsOneWidget);
  });

  testWidgets(
    'money runs low before the budget does: the daily amount says so',
    (tester) async {
      await pump(tester, _home(budget: _budget(), pace: _pace(perDay: 90000)));
      expect(find.text('theo tiền trong ví'), findsOneWidget);
    },
  );

  testWidgets('over the budget', (tester) async {
    await pump(
      tester,
      _home(
        budget: _budget(spent: 21700000),
        pace: _pace(spent: 21700000, perDay: 0, label: PaceLabel.over),
      ),
    );
    expect(find.text('Vượt'), findsOneWidget);
    expect(find.text('700.000 ₫'), findsOneWidget);
    expect(find.text('Đã vượt'), findsOneWidget);
  });

  testWidgets('without a budget: forecast, last month and a way to set one', (
    tester,
  ) async {
    await pump(
      tester,
      _home(),
      forecast: StubSpendForecastViewModel(forecast: _forecast(budget: false)),
      insights: [boardInsights().first, boardInsights().last],
    );
    expect(find.text('Dự báo cả tháng'), findsOneWidget);
    expect(find.text('18.000.000 ₫'), findsOneWidget);
    expect(find.text('Tháng trước'), findsOneWidget);
    expect(find.text('17.200.000 ₫'), findsOneWidget);
    expect(find.textContaining('hạn mức'), findsNothing);
    expect(find.text('Sửa ngân sách'), findsNothing);
    expect(find.textContaining('Xem cả 2'), findsNothing);
    await golden('month_spending_no_budget');
    await tap(tester, 'Lập ngân sách');
    expect(opened.last.$1, '/budgets?on=2026-11-01');
  });

  testWidgets('the first days: spent so far, no forecast', (tester) async {
    await pump(
      tester,
      _home(),
      forecast: StubSpendForecastViewModel(
        forecast: _forecast(budget: false, ready: false),
      ),
    );
    expect(find.byType(SpendForecastChart), findsOneWidget);
    expect(find.textContaining('Dự báo'), findsNothing);
    expect(find.text('Tháng trước'), findsOneWidget);
  });

  testWidgets('forecasts off: a plain bar instead of the chart', (
    tester,
  ) async {
    await pump(
      tester,
      _home(budget: budgetOf(21000000, 11400000), pace: _pace()),
      forecast: StubSpendForecastViewModel(),
    );
    expect(find.byType(SpendForecastChart), findsNothing);
    expect(find.byType(FreevaProgressBar), findsOneWidget);
  });

  testWidgets('a month without spending says so', (tester) async {
    await pump(tester, _home(rows: const []));
    expect(find.text('Tháng này chưa có khoản chi nào'), findsOneWidget);
    expect(find.text('Lập ngân sách'), findsOneWidget);
  });

  testWidgets('fits a 320 wide phone', (tester) async {
    await pump(
      tester,
      _home(budget: _budget(), pace: _short()),
      size: const Size(320, 1700),
    );
    expect(tester.takeException(), isNull);
    await golden('month_spending_short_320');
  });
}
