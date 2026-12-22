import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/widgets/balances_hidden_scope.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/money/money_text.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/insights/presentation/pages/insights_page.dart';
import 'package:mobile/features/insights/presentation/viewmodels/insights_view_model.dart';
import 'package:mobile/features/server_config/domain/server_config.dart';
import 'package:mobile/features/spend_forecast/data/spending_forecast_repository_impl.dart';
import 'package:mobile/features/spend_forecast/domain/spending_forecast.dart';
import 'package:mobile/features/spend_forecast/presentation/pages/spend_forecast_page.dart';
import 'package:mobile/features/spend_forecast/presentation/viewmodels/spend_forecast_view_model.dart';
import 'package:mobile/features/spend_forecast/presentation/widgets/spend_forecast_labels.dart';

import '../auto_suggest/auto_suggest_fakes.dart' show FakeAuth, FakeFlags;
import '../insights/insights_fakes.dart';

import 'package:mobile/features/budgets/domain/pace.dart';

import 'spend_forecast_fakes.dart';

Widget _app(Widget home) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppTheme.light,
  locale: const Locale('vi'),
  localizationsDelegates: S.localizationsDelegates,
  supportedLocales: S.supportedLocales,
  home: home,
);

void _tall(WidgetTester t) {
  t.view.physicalSize = const Size(390, 1600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  group('parse', () {
    test('ok with every field', () {
      final r = SpendingForecastRepositoryImpl.parse({
        'currencyCode': 'VND',
        'period': {
          'from': '2026-11-01',
          'to': '2026-11-30',
          'today': '2026-11-10',
        },
        'forecast': {
          'status': 'ok',
          'daysElapsed': 10,
          'daysInPeriod': 30,
          'spentMinor': '5400000',
          'forecastMinor': '16200000',
          'dailyAverageMinor': '540000',
          'budgetLimitMinor': '15000000',
          'risk': 'high',
          'overBudgetMinor': '1200000',
          'dailyAllowanceMinor': '480000',
          'previousMonthMinor': '11480000',
          'cumulative': [
            {'date': '2026-11-01', 'spentMinor': '300000'},
          ],
          'topCategories': [
            {
              'category': {
                'id': 'c1',
                'name': 'Ăn uống',
                'iconToken': 'food',
                'colorToken': null,
              },
              'spentMinor': '2160000',
              'sharePercent': 40,
            },
          ],
        },
      });
      final f = r.forecast!;
      expect(r.currencyCode, 'VND');
      expect(r.period?.today, '2026-11-10');
      expect(f.ready, isTrue);
      expect(f.forecastMinor, BigInt.from(16200000));
      expect(f.dailyAllowanceMinor, BigInt.from(480000));
      expect(f.cumulative.single.spentMinor, BigInt.from(300000));
      expect(f.topCategories.single.name, 'Ăn uống');
      expect(f.topCategories.single.sharePercent, 40);
    });

    test('balance outlook with every field, and without one', () {
      Map<String, dynamic> body(Object? balance) => {
        'currencyCode': 'VND',
        'period': null,
        'forecast': {
          'status': 'ok',
          'daysElapsed': 10,
          'daysInPeriod': 30,
          'spentMinor': '5400000',
          'forecastMinor': '16200000',
          'dailyAverageMinor': '540000',
          'budgetLimitMinor': null,
          'risk': null,
          'overBudgetMinor': null,
          'dailyAllowanceMinor': null,
          'previousMonthMinor': '0',
          'cumulative': [],
          'topCategories': [],
          'balance': balance,
        },
      };
      final b = SpendingForecastRepositoryImpl.parse(
        body({
          'balanceMinor': '48250000',
          'incomeAheadMinor': '18500000',
          'billsAheadMinor': '3200000',
          'dailySpendMinor': '540000',
          'variableAheadMinor': '10800000',
          'endMinor': '52750000',
          'endLowMinor': '50050000',
          'endHighMinor': '55450000',
          'runsOutOn': '2026-11-25',
        }),
      ).forecast!.balance!;
      expect(b.balanceMinor, BigInt.from(48250000));
      expect(b.endMinor, BigInt.from(52750000));
      expect(b.paceKnown, isTrue);
      expect(b.runsOutOn, '2026-11-25');
      final unknown = SpendingForecastRepositoryImpl.parse(
        body({
          'balanceMinor': '1',
          'incomeAheadMinor': '0',
          'billsAheadMinor': '0',
          'dailySpendMinor': null,
          'variableAheadMinor': null,
          'endMinor': '1',
          'endLowMinor': '1',
          'endHighMinor': '1',
          'runsOutOn': null,
        }),
      ).forecast!.balance!;
      expect(unknown.paceKnown, isFalse);
      expect(unknown.runsOutOn, isNull);
      expect(
        SpendingForecastRepositoryImpl.parse(body(null)).forecast!.balance,
        isNull,
      );
    });

    test('insufficient with nulls inside', () {
      final f = SpendingForecastRepositoryImpl.parse({
        'currencyCode': 'VND',
        'period': null,
        'forecast': {
          'status': 'insufficient',
          'daysElapsed': 2,
          'daysInPeriod': 30,
          'spentMinor': '100',
          'forecastMinor': null,
          'dailyAverageMinor': '50',
          'budgetLimitMinor': null,
          'risk': null,
          'overBudgetMinor': null,
          'dailyAllowanceMinor': null,
          'previousMonthMinor': '0',
          'cumulative': [],
          'topCategories': [],
        },
      }).forecast!;
      expect(f.status, SpendForecastStatus.insufficient);
      expect(f.ready, isFalse);
      expect(f.forecastMinor, isNull);
      expect(f.budgetLimitMinor, isNull);
    });

    test('forecast null when off', () {
      final r = SpendingForecastRepositoryImpl.parse({
        'currencyCode': null,
        'period': null,
        'forecast': null,
      });
      expect(r.forecast, isNull);
    });
  });

  group('view model', () {
    late FakeSpendingForecastRepository repo;
    late FakeFlags flags;
    late FakeAuth auth;
    late DefaultSpendForecastViewModel model;

    setUp(() {
      repo = FakeSpendingForecastRepository()..answer = boardResult();
      flags = FakeFlags()..on = {FeatureFlags.forecast};
      auth = FakeAuth();
      model = DefaultSpendForecastViewModel(repo, flags, auth);
    });

    test('flag off: no call, nothing shown', () async {
      flags.on = {};
      await model.load();
      expect(repo.calls, 0);
      expect(model.forecast, isNull);
      expect(model.loaded, isTrue);
    });

    test('loads the forecast', () async {
      await model.load();
      expect(repo.calls, 1);
      expect(model.forecast?.forecastMinor, BigInt.from(16200000));
      expect(model.currencyCode, 'VND');
    });

    test('error hides it; expired session is reported', () async {
      await model.load();
      repo.failure = const AuthFailure(AuthError.expired);
      await model.load();
      expect(model.forecast, isNull);
      expect(model.failure?.code, AuthError.expired);
      expect(auth.expired, 1);
    });
  });

  group('labels (vi)', () {
    final s = lookupS(const Locale('vi'));
    String money(BigInt v) => formatMoneyText(v, 0, 'vi');

    test('pace chip per label, none without one', () {
      expect(paceChip(s, PaceLabel.onTrack), (
        'Đúng nhịp',
        ForecastTone.success,
      ));
      expect(paceChip(s, PaceLabel.fast), ('Hơi nhanh', ForecastTone.warning));
      expect(paceChip(s, PaceLabel.short), ('Thiếu tiền', ForecastTone.danger));
      expect(paceChip(s, null), isNull);
    });

    test('allowance tile, else last month', () {
      expect(forecastSideTile(s, boardForecast(), money), (
        'Để không vượt, mỗi ngày',
        'dưới 480.000',
        ForecastTone.success,
      ));
      expect(forecastSideTile(s, boardForecast(noBudget: true), money), (
        'Tháng trước',
        '11.480.000',
        ForecastTone.neutral,
      ));
    });

    test('legend compares with the budget, else last month', () {
      expect(
        forecastCompare(s, boardForecast(), money),
        'Ngân sách 15.000.000',
      );
      expect(
        forecastCompare(s, boardForecast(noBudget: true), money),
        'Tháng trước 11.480.000',
      );
    });

    test('chart is read out with or without a budget', () {
      expect(
        forecastChartLabel(s, boardForecast(), money),
        'Đã chi 5.400.000 sau 10 ngày, dự báo 16.200.000 cuối tháng, '
        'ngân sách 15.000.000',
      );
      expect(
        forecastChartLabel(s, boardForecast(noBudget: true), money),
        'Đã chi 5.400.000 sau 10 ngày, dự báo 16.200.000 cuối tháng',
      );
    });
  });

  group('Phân tích', () {
    tearDown(() => getIt.reset());

    testWidgets('shows the card even with no insights', (t) async {
      _tall(t);
      final forecast = StubSpendForecastViewModel(forecast: boardForecast());
      getIt
        ..registerSingleton<InsightsViewModel>(
          StubInsightsViewModel(items: const []),
        )
        ..registerSingleton<SpendForecastViewModel>(forecast);
      await t.pumpWidget(_app(const InsightsPage()));
      await t.pump();
      expect(find.text('Dự báo chi cuối tháng 11'), findsOneWidget);
      expect(find.text('16.200.000'), findsOneWidget);
      expect(find.text('Dễ vượt'), findsOneWidget);
      expect(find.text('Chưa có điều gì đáng chú ý'), findsOneWidget);
      expect(forecast.loads, 1);
    });

    testWidgets('no card when off or failed', (t) async {
      _tall(t);
      getIt
        ..registerSingleton<InsightsViewModel>(StubInsightsViewModel())
        ..registerSingleton<SpendForecastViewModel>(
          StubSpendForecastViewModel(
            failure: const AuthFailure(AuthError.network),
          ),
        );
      await t.pumpWidget(_app(const InsightsPage()));
      await t.pump();
      expect(find.textContaining('Dự báo chi'), findsNothing);
      expect(find.text('ĐÁNG CHÚ Ý · 4'), findsOneWidget);
    });

    testWidgets('too early: says so instead of a number', (t) async {
      _tall(t);
      getIt
        ..registerSingleton<InsightsViewModel>(StubInsightsViewModel())
        ..registerSingleton<SpendForecastViewModel>(
          StubSpendForecastViewModel(
            forecast: boardForecast(status: SpendForecastStatus.insufficient),
          ),
        );
      await t.pumpWidget(_app(const InsightsPage()));
      await t.pump();
      expect(
        find.text('Chưa đủ dữ liệu, xem lại sau vài ngày'),
        findsOneWidget,
      );
      expect(find.text('Dễ vượt'), findsNothing);
    });
  });

  group('Dự báo chi', () {
    tearDown(() => getIt.reset());

    testWidgets('board figures', (t) async {
      _tall(t);
      getIt.registerSingleton<SpendForecastViewModel>(
        StubSpendForecastViewModel(forecast: boardForecast()),
      );
      await t.pumpWidget(_app(const SpendForecastPage()));
      await t.pump();
      expect(find.text('Cuối tháng 11 có thể chi khoảng'), findsOneWidget);
      expect(find.text('Vượt ngân sách khoảng 1.200.000'), findsOneWidget);
      expect(find.text('Ngân sách 15tr'), findsOneWidget);
      expect(find.text('dưới 480.000'), findsOneWidget);
      expect(find.text('Ăn uống'), findsOneWidget);
    });

    testWidgets('end-of-month balance: figures and what they are made of', (
      t,
    ) async {
      _tall(t);
      getIt.registerSingleton<SpendForecastViewModel>(
        StubSpendForecastViewModel(forecast: boardForecast()),
      );
      await t.pumpWidget(_app(const SpendForecastPage()));
      await t.pump();
      expect(find.text('Cuối tháng 11 còn khoảng'), findsOneWidget);
      expect(find.text('52.750.000'), findsOneWidget);
      expect(find.text('Khoảng 50.050.000 đến 55.450.000'), findsOneWidget);
      expect(find.text('48.250.000'), findsOneWidget);
      expect(find.text('+18.500.000'), findsOneWidget);
      expect(find.text('−3.200.000'), findsOneWidget);
      expect(find.text('−10.800.000'), findsOneWidget);
      expect(find.textContaining('hết tiền'), findsNothing);
    });

    testWidgets('warns on the day the money runs out', (t) async {
      _tall(t);
      getIt.registerSingleton<SpendForecastViewModel>(
        StubSpendForecastViewModel(
          forecast: boardForecast(balance: boardBalance(runsOut: true)),
        ),
      );
      await t.pumpWidget(_app(const SpendForecastPage()));
      await t.pump();
      expect(find.text('−12.000.000'), findsOneWidget);
      expect(
        find.text('Với nhịp này, bạn sẽ hết tiền vào ngày 14/11'),
        findsOneWidget,
      );
    });

    testWidgets('short of money: says by how much, not how much to spend', (
      t,
    ) async {
      _tall(t);
      getIt.registerSingleton<SpendForecastViewModel>(
        StubSpendForecastViewModel(
          forecast: boardForecast(
            balance: boardBalance(runsOut: true),
            pace: boardPace(
              label: PaceLabel.short,
              shortfall: 1200000,
              dues: [
                PaceDue(
                  dueOn: DateTime(2026, 11, 25),
                  amountMinor: b(2700000),
                  kind: PaceDueKind.loan,
                  name: 'Khoản vay',
                ),
              ],
              excluded: [
                PaceExcluded(
                  name: 'Học phí',
                  amountMinor: b(6230000),
                  date: DateTime(2026, 11, 15),
                  ruleId: 'tuition',
                ),
              ],
            ),
          ),
        ),
      );
      await t.pumpWidget(_app(const SpendForecastPage()));
      await t.pump();
      expect(find.text('Thiếu tiền'), findsWidgets);
      expect(find.text('Khoản vay · 25/11'), findsOneWidget);
      expect(find.text('0 ₫'), findsOneWidget);
      expect(
        find.text(
          'Dù không chi thêm, bạn vẫn thiếu 1.200.000 ₫ để trả các khoản sắp đến.',
        ),
        findsOneWidget,
      );
      expect(find.text('Xem khoản sắp phải trả'), findsOneWidget);
      expect(find.text('Thêm khoản thu sắp về'), findsOneWidget);
      expect(find.text('Ngân sách còn lại'), findsOneWidget);
      expect(find.textContaining('dưới 480.000'), findsNothing);
      expect(
        find.text('Học phí 6.230.000 không tính vào ngân sách'),
        findsOneWidget,
      );
      expect(find.text('Đổi'), findsOneWidget);
    });

    testWidgets('hidden balances: wallet money goes, the budget stays', (
      t,
    ) async {
      _tall(t);
      getIt.registerSingleton<SpendForecastViewModel>(
        StubSpendForecastViewModel(
          forecast: boardForecast(
            balance: boardBalance(runsOut: true),
            pace: boardPace(label: PaceLabel.short, shortfall: 1200000),
          ),
        ),
      );
      await t.pumpWidget(
        _app(
          const BalancesHiddenScope(hidden: true, child: SpendForecastPage()),
        ),
      );
      await t.pump();
      for (final secret in [
        '12.000.000',
        '2.000.000',
        'bạn vẫn thiếu 1.200.000',
      ]) {
        expect(find.textContaining(secret), findsNothing, reason: secret);
      }
      // The budget card below keeps its figures.
      expect(find.text('16.200.000'), findsOneWidget);
    });

    testWidgets('too early for the pace: still shows what is certain', (
      t,
    ) async {
      _tall(t);
      final known = BalanceOutlook(
        balanceMinor: BigInt.zero,
        incomeAheadMinor: BigInt.zero,
        billsAheadMinor: BigInt.zero,
        endMinor: BigInt.zero,
        endLowMinor: BigInt.zero,
        endHighMinor: BigInt.zero,
      );
      expect(known.paceKnown, isFalse);
      getIt.registerSingleton<SpendForecastViewModel>(
        StubSpendForecastViewModel(
          forecast: boardForecast(
            status: SpendForecastStatus.insufficient,
            balance: BalanceOutlook(
              balanceMinor: BigInt.from(48250000),
              incomeAheadMinor: BigInt.from(18500000),
              billsAheadMinor: BigInt.from(3200000),
              endMinor: BigInt.from(63550000),
              endLowMinor: BigInt.from(63550000),
              endHighMinor: BigInt.from(63550000),
            ),
          ),
        ),
      );
      await t.pumpWidget(_app(const SpendForecastPage()));
      await t.pump();
      expect(find.text('63.550.000'), findsOneWidget);
      expect(find.textContaining('Chưa gồm chi thường ngày'), findsOneWidget);
      expect(find.textContaining('Khoảng'), findsNothing);
      expect(find.text('Chưa đủ dữ liệu'), findsOneWidget);
    });

    testWidgets('too early: empty state', (t) async {
      _tall(t);
      getIt.registerSingleton<SpendForecastViewModel>(
        StubSpendForecastViewModel(
          forecast: boardForecast(status: SpendForecastStatus.insufficient),
        ),
      );
      await t.pumpWidget(_app(const SpendForecastPage()));
      await t.pump();
      expect(find.text('Chưa đủ dữ liệu'), findsOneWidget);
      expect(find.text('Xem lại sau vài ngày.'), findsOneWidget);
    });
  });
  group('review', () {
    tearDown(() => getIt.reset());

    testWidgets('Phân tích says how far over and hides the balance', (t) async {
      _tall(t);
      getIt
        ..registerSingleton<InsightsViewModel>(StubInsightsViewModel())
        ..registerSingleton<SpendForecastViewModel>(
          StubSpendForecastViewModel(forecast: boardForecast()),
        );
      await t.pumpWidget(
        _app(const BalancesHiddenScope(hidden: true, child: InsightsPage())),
      );
      await t.pump();
      expect(find.text('Vượt ngân sách khoảng 1.200.000'), findsOneWidget);
      expect(find.textContaining('52.750.000'), findsNothing);
      expect(find.textContaining('••••••'), findsOneWidget);
    });

    testWidgets('coming back from "Đổi" loads the forecast again', (t) async {
      _tall(t);
      final model = StubSpendForecastViewModel(
        forecast: boardForecast(
          pace: boardPace(
            excluded: [
              PaceExcluded(
                name: 'Học phí',
                amountMinor: b(6230000),
                date: DateTime(2026, 11, 15),
                ruleId: 'tuition',
              ),
            ],
          ),
        ),
      );
      getIt.registerSingleton<SpendForecastViewModel>(model);
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const SpendForecastPage()),
          GoRoute(
            path: '/me/recurring/:id',
            builder: (_, _) => const Scaffold(),
          ),
        ],
      );
      await t.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('vi'),
          localizationsDelegates: S.localizationsDelegates,
          supportedLocales: S.supportedLocales,
          routerConfig: router,
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Đổi'));
      await t.pumpAndSettle();
      final before = model.loads;
      router.pop();
      await t.pumpAndSettle();
      expect(model.loads, before + 1);
    });

    testWidgets('an excluded bill still to pay is hidden', (t) async {
      _tall(t);
      getIt.registerSingleton<SpendForecastViewModel>(
        StubSpendForecastViewModel(
          forecast: boardForecast(
            pace: boardPace(
              excluded: [
                PaceExcluded(
                  name: 'Học phí',
                  amountMinor: b(6230000),
                  date: DateTime(2026, 11, 15),
                  ruleId: 'tuition',
                ),
              ],
            ),
          ),
        ),
      );
      await t.pumpWidget(
        _app(
          const BalancesHiddenScope(hidden: true, child: SpendForecastPage()),
        ),
      );
      await t.pump();
      expect(find.textContaining('6.230.000'), findsNothing);
    });

    testWidgets('over budget: last month instead of "under 0"', (t) async {
      await t.pumpWidget(_app(const SizedBox()));
      final s = S.of(t.element(find.byType(SizedBox)));
      final side = forecastSideTile(
        s,
        boardForecast(dailyAllowance: 0),
        (v) => '$v',
      );
      expect(side.$1, s.spendForecastLastMonth);
    });
  });
}
