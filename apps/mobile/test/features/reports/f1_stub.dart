import 'package:dartz/dartz.dart';

import '../../support/server_config_fixture.dart';

import 'package:flutter/material.dart';
import 'package:mobile/core/analytics/analytics_event.dart';
import 'package:mobile/core/analytics/analytics_service.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:mobile/features/budgets/domain/budget.dart';
import 'package:mobile/features/budgets/domain/budget_use_cases.dart';
import 'package:mobile/features/reports/domain/report.dart';
import 'package:mobile/features/reports/domain/report_flow.dart';
import 'package:mobile/features/reports/domain/report_holdings.dart';
import 'package:mobile/features/reports/domain/report_use_cases.dart';
import 'package:mobile/features/reports/presentation/viewmodels/report_view_model.dart';
import 'package:mobile/features/wallets/domain/wallet.dart';

import '../auth/fakes.dart';
import '../home/home_fakes.dart' show FakeProfileViewModel, FakeSyncViewModel;
import '../home/fixtures.dart' show budgetOf;

BigInt _b(int v) => BigInt.from(v);

CashflowCategoryRow _cat(
  String id,
  String name,
  int spend, {
  String? parent,
  String? parentName,
  int count = 3,
}) => CashflowCategoryRow(
  categoryId: id,
  parentId: parent,
  currency: 'VND',
  incomeMinor: BigInt.zero,
  expenseMinor: _b(-spend),
  transactionCount: count,
  name: name,
  parentName: parentName,
);

CashflowAccountRow _wallet(
  String id,
  String name,
  WalletType type,
  int income,
  int expense,
) => CashflowAccountRow(
  accountId: id,
  currency: 'VND',
  incomeMinor: _b(income),
  expenseMinor: _b(-expense),
  transferMinor: BigInt.zero,
  netMinor: _b(income - expense),
  name: name,
  type: type,
);

ReportPeriod _month(String from, String to) => ReportPeriod(
  kind: ReportPeriodKind.month,
  from: from,
  to: to,
  timezone: 'Asia/Ho_Chi_Minh',
  fiscalMonthStartDay: 1,
);

/// October 2026 as drawn in the canvas: 18,5tr in, 9,32tr out.
CashflowReport october() => CashflowReport(
  period: _month('2026-10-01', '2026-10-31'),
  totals: [
    CashflowTotal(
      currency: 'VND',
      incomeMinor: _b(18500000),
      expenseMinor: _b(-9320000),
      netMinor: _b(9180000),
    ),
  ],
  byCategory: [
    _cat('coffee', 'Cà phê', 1200000, parent: 'food', parentName: 'Ăn uống'),
    _cat('out', 'Ăn ngoài', 2341600, parent: 'food', parentName: 'Ăn uống'),
    _cat('rent', 'Nhà ở', 2236800),
    _cat('bus', 'Đi lại', 1677600),
    _cat('shop', 'Mua sắm', 600000),
    _cat('health', 'Sức khoẻ', 400000),
    _cat('fun', 'Giải trí', 350000),
    _cat('learn', 'Giáo dục', 250000),
    _cat('gift', 'Quà tặng', 150000),
    _cat('misc', 'Linh tinh', 114000),
    CashflowCategoryRow(
      categoryId: 'salary',
      parentId: null,
      currency: 'VND',
      incomeMinor: _b(18500000),
      expenseMinor: BigInt.zero,
      transactionCount: 1,
      name: 'Lương',
    ),
  ],
  byAccount: [
    _wallet('vcb', 'Vietcombank', WalletType.bank, 18500000, 712000),
    _wallet('card', 'Thẻ chính', WalletType.credit, 0, 4498000),
    _wallet('cash', 'Tiền mặt', WalletType.cash, 0, 2430000),
    _wallet('momo', 'MoMo', WalletType.ewallet, 500000, 1680000),
  ],
  // 48.250.000 now; the month saved 9.180.000, so 39.070.000 a month ago.
  walletBalances: [
    WalletBalance(
      currency: 'VND',
      endMinor: _b(48250000),
      previousEndMinor: _b(39070000),
    ),
  ],
);

/// The same figures as a custom range, which is how the server labels it.
CashflowReport _asRange(CashflowReport report, String from, String to) =>
    CashflowReport(
      period: ReportPeriod(
        kind: ReportPeriodKind.range,
        from: from,
        to: to,
        timezone: report.period.timezone,
        fiscalMonthStartDay: report.period.fiscalMonthStartDay,
      ),
      totals: report.totals,
      byCategory: report.byCategory,
      byAccount: report.byAccount,
      walletBalances: report.walletBalances,
    );

CashflowReport _asMonth(CashflowReport report, String from, String to) =>
    CashflowReport(
      period: _month(from, to),
      totals: report.totals,
      byCategory: report.byCategory,
      byAccount: report.byAccount,
      walletBalances: report.walletBalances,
    );

CashflowReport _empty(String from, String to) => CashflowReport(
  period: _month(from, to),
  totals: const [],
  byCategory: const [],
  byAccount: const [],
);

TrendReport _trend(ReportPeriodKind kind) {
  const spend = [7800000, 10600000, 8900000, 11200000, 9900000, 9320000];
  const starts = [
    '2026-05-01',
    '2026-06-01',
    '2026-07-01',
    '2026-08-01',
    '2026-09-01',
    '2026-10-01',
  ];
  const ends = [
    '2026-05-31',
    '2026-06-30',
    '2026-07-31',
    '2026-08-31',
    '2026-09-30',
    '2026-10-31',
  ];
  return TrendReport(
    kind: kind,
    buckets: [
      for (var i = 0; i < spend.length; i++)
        TrendBucket(
          from: starts[i],
          to: ends[i],
          totals: [
            TrendTotal(
              currency: 'VND',
              incomeMinor: BigInt.zero,
              expenseMinor: _b(-spend[i]),
            ),
          ],
        ),
    ],
  );
}

/// Canned data: October 2026 (previous: September 9,9tr), anything else empty.
class StubReportCases implements ReportUseCases {
  StubReportCases({
    this.flowEmpty = false,
    this.flowFails = false,
    this.holdingsFail = false,
    this.noHoldings = false,
    this.finished = false,
  });

  /// Buckets with nothing in them: the cash flow card says there is none.
  final bool flowEmpty;
  final bool flowFails;
  final bool holdingsFail;

  /// Holdings that answer with no debt and no investment.
  final bool noHoldings;

  /// September has the same figures as October, as a month that is over.
  final bool finished;

  /// How many times the totals were asked for.
  int cashflowCalls = 0;

  @override
  Future<Either<AuthFailure, NamedCashflow>> loadCashflow(
    ReportPeriodQuery query,
  ) async {
    cashflowCalls++;
    final current = query.on == null || query.on!.startsWith('2026-10');
    final report = current
        ? october()
        : finished && query.on!.startsWith('2026-09')
        ? _asMonth(october(), '2026-09-01', '2026-09-30')
        : _empty('2026-03-01', '2026-03-31');
    return right(
      NamedCashflow(
        currencies: const [WalletCurrency('VND', 0)],
        report: query.kind == ReportPeriodKind.range
            ? _asRange(report, query.from!, query.to!)
            : report,
      ),
    );
  }

  @override
  Future<Either<AuthFailure, CashflowReport>> loadPrevious(
    ReportPeriod period, {
    String? today,
  }) async => right(
    CashflowReport(
      period: _month('2026-09-01', '2026-09-21'),
      totals: [
        CashflowTotal(
          currency: 'VND',
          incomeMinor: _b(17000000),
          expenseMinor: _b(-9900000),
          netMinor: _b(7100000),
        ),
      ],
      byCategory: const [],
      byAccount: const [],
    ),
  );

  @override
  Future<Either<AuthFailure, FlowReport>> loadFlow(ReportPeriod period) async {
    if (flowFails) return left(const AuthFailure(AuthError.unavailable));
    if (flowEmpty || !period.from.startsWith('2026-10')) {
      return right(
        FlowReport(
          kind: period.kind,
          from: period.from,
          to: period.to,
          granularity: FlowGranularity.day,
          buckets: const [],
        ),
      );
    }
    // 1..21 October: the salary on the 5th, 9.320.000 spent in all.
    const spend = <int>[
      250000, 400000, 300000, 600000, 350000, 500000, 700000, //
      400000, 650000, 500000, 350000, 300000, 450000, 380000, //
      280000, 300000, 420000, 350000, 230000, 160000,
    ];
    final last = 9320000 - spend.fold<int>(0, (a, b) => a + b);
    final days = <int>[...spend, last];
    return right(
      FlowReport(
        kind: period.kind,
        from: period.from,
        to: period.to,
        granularity: FlowGranularity.day,
        buckets: [
          for (var i = 0; i < days.length; i++)
            TrendBucket(
              from: '2026-10-${(i + 1).toString().padLeft(2, '0')}',
              to: '2026-10-${(i + 1).toString().padLeft(2, '0')}',
              totals: [
                TrendTotal(
                  currency: 'VND',
                  incomeMinor: _b(i == 4 ? 18500000 : 0),
                  expenseMinor: _b(-days[i]),
                ),
              ],
            ),
        ],
      ),
    );
  }

  @override
  Future<Either<AuthFailure, HoldingsReport>> loadHoldings(
    ReportPeriod period,
  ) async {
    if (holdingsFail) return left(const AuthFailure(AuthError.unavailable));
    if (noHoldings) {
      return right(
        HoldingsReport(
          kind: period.kind,
          from: period.from,
          to: period.to,
          debt: const [],
          investments: const [],
          nextLoanDue: const [],
        ),
      );
    }
    return right(
      HoldingsReport(
        kind: period.kind,
        from: period.from,
        to: period.to,
        debt: [
          DebtChange(
            currency: 'VND',
            start: _b(128965000),
            end: _b(125365000),
            change: _b(-3600000),
            paid: _b(6700000),
            borrowed: _b(3100000),
          ),
        ],
        investments: [
          InvestChange(
            currency: 'VND',
            startValue: _b(150000000),
            endValue: _b(153650000),
            invested: _b(5000000),
            withdrawn: BigInt.zero,
            pnl: _b(-1350000),
            pnlBps: -87,
          ),
        ],
        nextLoanDue: [
          LoanDue(currency: 'VND', dueOn: '2026-11-05', amount: _b(5200000)),
        ],
      ),
    );
  }

  @override
  Future<Either<AuthFailure, TrendReport>> loadTrend(
    ReportPeriodKind kind, {
    String? on,
  }) async => right(_trend(kind));
}

class _NoAnalytics implements AnalyticsService {
  @override
  void track(AnalyticsEvent event) {}
}

/// Registers a report model fed by [StubReportCases] (today: 21/10/2026).
Future<Widget> f1App(
  Widget page, {
  bool dark = false,
  double scale = 1,
  StubReportCases? cases,
  BudgetUseCases? budget,
}) async {
  await getIt.reset();
  registerTestServerConfig();
  final auth =
      DefaultAuthViewModel(
          DefaultAuthUseCases(
            AuthRepositoryImpl(
              FakeApi(),
              MemoryVault(),
              FakeBiometrics(),
              testServerConfigModel(),
            ),
            testServerConfigModel(),
          ),
        )
        ..stage = AuthStage.unlocked
        ..hasPin = true
        ..ready = true;
  getIt.registerSingleton<AuthViewModel>(auth);
  getIt.registerSingleton<BudgetUseCases>(budget ?? NoBudget());
  getIt.registerSingleton<ReportViewModel>(
    DefaultReportViewModel(
      cases ?? StubReportCases(),
      auth,
      _NoAnalytics(),
      FakeProfileViewModel(),
      FakeSyncViewModel(),
      clock: () => DateTime(2026, 10, 21),
    ),
  );
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: dark ? AppTheme.dark : AppTheme.light,
    locale: const Locale('vi'),
    localizationsDelegates: S.localizationsDelegates,
    supportedLocales: S.supportedLocales,
    home: MediaQuery.withClampedTextScaling(
      minScaleFactor: scale,
      maxScaleFactor: scale,
      child: page,
    ),
  );
}

/// A month's budget of [limit] with [spent] used.
class MonthBudget extends NoBudget {
  MonthBudget({required this.limit, required this.spent});

  final int limit;
  final int spent;

  @override
  Future<Either<AuthFailure, BudgetCurrent>> current({
    String? on,
    BudgetApplyTo? applyTo,
  }) async {
    calls++;
    final budget = budgetOf(limit, spent);
    return right(BudgetCurrent(budget: budget, period: budget.period));
  }
}

/// No monthly budget set: the report offers to set one.
class NoBudget implements BudgetUseCases {
  /// How many times the month budget was asked for.
  int calls = 0;

  @override
  Future<Either<AuthFailure, BudgetCurrent>> current({
    String? on,
    BudgetApplyTo? applyTo,
  }) async {
    calls++;
    return right(
      const BudgetCurrent(
        budget: null,
        period: BudgetPeriod(
          from: '2026-10-01',
          to: '2026-10-31',
          timezone: 'Asia/Ho_Chi_Minh',
          fiscalMonthStartDay: 1,
        ),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
