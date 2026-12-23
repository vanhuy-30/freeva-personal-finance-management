import 'package:mobile/features/onboarding/domain/onboarding_answers.dart';
import 'package:mobile/features/budgets/domain/budget.dart';
import 'package:flutter/material.dart';

import '../../support/server_config_fixture.dart';

import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/balances_hidden_scope.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:mobile/features/goals/domain/goal.dart';
import 'package:mobile/features/goals/presentation/viewmodels/goal_view_model.dart';
import 'package:mobile/features/home/presentation/pages/home_page.dart';
import 'package:mobile/features/home/presentation/viewmodels/home_view_model.dart';
import 'package:mobile/features/reports/domain/report.dart';
import 'package:mobile/features/sync/domain/sync_item.dart';
import 'package:mobile/features/transactions/domain/transaction.dart';
import 'package:mobile/features/wallets/domain/wallet.dart';

import '../auth/fakes.dart';
import '../goals/goal_stub.dart' show FakeGoalUseCases, goal, goalWallets;
import '../wallets/d1_stub.dart' show StubWalletViewModel;
import 'fixtures.dart';
import 'home_fakes.dart';

/// Registers [model] (plus an unlocked auth model for the session banner)
/// and returns the Overview page in a themed app.
Future<Widget> homeApp(
  StubHomeViewModel model, {
  bool dark = false,
  double scale = 1,
  List<Goal>? goals,
}) async {
  await getIt.reset();
  registerTestServerConfig();
  getIt.registerSingleton<HomeViewModel>(model);
  final auth = getIt.registerSingleton<AuthViewModel>(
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
      ..ready = true,
  );
  if (goals != null) {
    final goalModel = GoalViewModel(
      FakeGoalUseCases(goals: goals),
      StubWalletViewModel(wallets: goalWallets()),
      FakeProfileViewModel(),
      auth,
    );
    await goalModel.load();
    getIt.registerSingleton<GoalViewModel>(goalModel);
  }
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: dark ? AppTheme.dark : AppTheme.light,
    locale: const Locale('vi'),
    localizationsDelegates: S.localizationsDelegates,
    supportedLocales: S.supportedLocales,
    home: MediaQuery.withClampedTextScaling(
      minScaleFactor: scale,
      maxScaleFactor: scale,
      child: BalancesHiddenScope(
        hidden: model.balancesHidden,
        child: const HomePage(),
      ),
    ),
  );
}

/// The two goals of board BHome (PA 3), for the "Mục tiêu" tile.
List<Goal> pa3Goals() => [
  goal(),
  goal(
    id: 'trip',
    kind: 'travel',
    name: 'Du lịch',
    target: 15000000,
    current: 12000000,
  ),
];

/// Goals shown in [state]: the PA 3 boards have two.
List<Goal>? homeGoals(String state) =>
    const {'ready', 'hidden'}.contains(state) ? pa3Goals() : null;

/// The designed states (B1–B8, PA 3 for the ready board) plus the first-run
/// Overview (A1.7).
StubHomeViewModel homeState(String name) => switch (name) {
  'hidden' => StubHomeViewModel(
    data: pa3Overview(),
    balancesHidden: true,
  )..today = DateTime(2026, 11, 10, 9, 30),
  'multi' => StubHomeViewModel(
    data: overview(
      net: [worth('VND', 48250000), worth('USD', 125000)],
      wallets: [
        wallet('vcb', 'Vietcombank'),
        wallet('cash', 'Tiền mặt'),
        wallet('momo', 'MoMo'),
        wallet('tcb', 'Techcombank'),
        wallet('usd', 'Ngoại tệ', currency: 'USD'),
      ],
      flow: month(extra: [usdSpend()]),
      budget: budgetOf(15000000, 9320000),
      pace: paceOf(
        spent: 9320000,
        forecast: 14400000,
        perDay: 284000,
        dues: const [],
      ),
    ),
  ),
  'debt' => StubHomeViewModel(
    data: overview(
      // 59,25 tr in wallets, 17,4 tr owed on the two cards.
      net: [
        NetWorthTotal(
          currency: 'VND',
          assetsMinor: b(59250000),
          liabilitiesMinor: b(-17400000),
          netWorthMinor: b(41850000),
        ),
      ],
      budget: budgetOf(15000000, 9320000),
      pace: paceOf(
        spent: 9320000,
        label: PaceLabel.fast,
        forecast: 15600000,
        perDay: 210000,
        top: 'Ăn uống',
        dues: const [],
      ),
      wallets: [
        wallet('vcb', 'Vietcombank'),
        wallet('cash', 'Tiền mặt', type: WalletType.cash),
        wallet(
          'main',
          'Thẻ chính',
          type: WalletType.credit,
          balance: -15600000,
          limit: 20000000,
          dueDay: 25,
        ),
        wallet(
          'travel',
          'Thẻ du lịch',
          type: WalletType.credit,
          balance: -1800000,
          limit: 10000000,
          dueDay: 12,
        ),
      ],
    ),
  ),
  // 1/11: nothing recorded this month yet; last month's rows are still the
  // most recent ones, so the first-run checklist does not show.
  'newMonth' => StubHomeViewModel(
    data: overview(
      net: [worth('VND', 57430000)],
      flow: month(
        income: 0,
        expense: 0,
        rows: const [],
        from: '2026-11-01',
        to: '2026-11-30',
      ),
      previous: month(expense: 11480000),
      before: month(
        rows: [
          spend('food', 2341600),
          spend('home', 2236800),
          spend('bus', 1677600),
        ],
        from: '2026-09-01',
        to: '2026-09-30',
      ),
      previousBudget: budgetOf(15000000, 15600000),
    ),
  )..today = DateTime(2026, 11, 1, 9, 30),
  'loading' => StubHomeViewModel(status: HomeStatus.loading),
  'offline' => StubHomeViewModel(
    status: HomeStatus.offline,
    data: overview(
      budget: budgetOf(15000000, 9320000),
      pace: paceOf(
        spent: 9320000,
        forecast: 14400000,
        perDay: 284000,
        dues: const [],
      ),
    ),
    pending: [highlands()],
  ),
  'error' => StubHomeViewModel(status: HomeStatus.error),
  // Board ObHome: picked "Chi tiêu và ngân sách" and "Trả nợ", set a budget at
  // onboarding, no wallet yet.
  'firstRun' => StubHomeViewModel(
    hasPin: false,
    purposes: const [OnboardingGoal.track, OnboardingGoal.debt],
    data: overview(
      net: [worth('VND', 0)],
      wallets: const [],
      flow: month(income: 0, expense: 0, rows: const []),
      rows: const [],
      budget: budgetOf(10000000, 0),
      pace: _firstDayPace(),
    ),
  ),
  // Board ObHomeBudget: the same person with 3 wallets.
  'firstRunWallets' => StubHomeViewModel(
    hasPin: false,
    purposes: const [OnboardingGoal.track, OnboardingGoal.debt],
    data: overview(
      net: [worth('VND', 38450000)],
      wallets: [
        wallet('cash', 'Ví tiền mặt'),
        wallet('vcb', 'Vietcombank'),
        wallet('momo', 'MoMo'),
      ],
      flow: month(income: 0, expense: 0, rows: const []),
      rows: const [],
      budget: budgetOf(10000000, 0),
      pace: _firstDayPace(),
    ),
  ),
  // Board BHomePin: set up except for the PIN.
  'pin' => StubHomeViewModel(
    hasPin: false,
    data: pa3Overview(),
  )..today = DateTime(2026, 11, 10, 9, 30),
  _ => StubHomeViewModel(
    data: pa3Overview(),
  )..today = DateTime(2026, 11, 10, 9, 30),
};

/// A coffee still waiting to sync (offline board).
SyncQueueItem highlands() => SyncQueueItem(
  opId: 'op-1',
  clientId: '11111111-1111-4111-8111-111111111111',
  action: SyncAction.create,
  type: TransactionType.expense,
  occurredOn: '2026-10-21',
  categoryId: 'coffee',
  merchant: 'Highlands',
  legs: const [
    SyncLeg(
      clientId: '22222222-2222-4222-8222-222222222222',
      accountId: 'cash',
      currencyCode: 'VND',
      amountMinor: '-55000',
    ),
  ],
  createdAt: DateTime(2026, 10, 21, 9, 12),
  retryCount: 0,
  status: SyncItemStatus.pending,
  review: false,
);

/// Nothing spent yet: no verdict and no forecast.
Pace _firstDayPace() => paceOf(
  limit: 10000000,
  spent: 0,
  label: null,
  forecast: 0,
  perDay: 909000,
  dues: const [],
);
