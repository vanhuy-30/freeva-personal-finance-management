import 'package:dartz/dartz.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/budgets/domain/pace.dart';
import 'package:mobile/features/spend_forecast/domain/spending_forecast.dart';
import 'package:mobile/features/spend_forecast/domain/spending_forecast_repository.dart';
import 'package:mobile/features/spend_forecast/presentation/viewmodels/spend_forecast_view_model.dart';

const b = BigInt.from;

const boardPeriod = SpendForecastPeriod(
  from: '2026-11-01',
  to: '2026-11-30',
  today: '2026-11-10',
);

/// Ten days in: 48.250.000 in the wallets, the salary still to come, rent and
/// bills, and 540.000 a day for the 20 days left.
BalanceOutlook boardBalance({bool runsOut = false}) => BalanceOutlook(
  balanceMinor: b(runsOut ? 2000000 : 48250000),
  incomeAheadMinor: b(runsOut ? 0 : 18500000),
  billsAheadMinor: b(3200000),
  variableAheadMinor: b(10800000),
  endMinor: b(runsOut ? -12000000 : 52750000),
  endLowMinor: b(runsOut ? -14700000 : 50050000),
  endHighMinor: b(runsOut ? -9300000 : 55450000),
  runsOutOn: runsOut ? '2026-11-14' : null,
);

/// Boards S.2 / S.3: ten days into a 30-day November, over the budget.
SpendingForecast boardForecast({
  int dailyAllowance = 480000,
  BigInt? budget,
  bool noBudget = false,
  BalanceOutlook? balance,
  bool noBalance = false,
  SpendForecastStatus status = SpendForecastStatus.ok,
  Pace? pace,
}) {
  const steps = [0.3, 0.6, 1.4, 1.6, 2.2, 2.5, 3.1, 4.4, 4.9, 5.4];
  return SpendingForecast(
    status: status,
    daysElapsed: 10,
    daysInPeriod: 30,
    spentMinor: b(5400000),
    forecastMinor: status == SpendForecastStatus.ok ? b(16200000) : null,
    dailyAverageMinor: b(540000),
    budgetLimitMinor: noBudget ? null : (budget ?? b(15000000)),
    pace: pace ?? (noBudget ? null : boardPace()),
    overBudgetMinor: noBudget ? null : b(1200000),
    dailyAllowanceMinor: noBudget ? null : b(dailyAllowance),
    previousMonthMinor: b(11480000),
    balance: noBalance ? null : (balance ?? boardBalance()),
    cumulative: [
      for (final (i, tr) in steps.indexed)
        SpendPoint(
          date: '2026-11-${(i + 1).toString().padLeft(2, '0')}',
          spentMinor: b((tr * 1000000).round()),
        ),
    ],
    topCategories: [
      SpendTopCategory(
        id: 'food',
        name: 'Ăn uống',
        iconToken: 'food',
        colorToken: null,
        spentMinor: b(2160000),
        sharePercent: 40,
      ),
      SpendTopCategory(
        id: 'shop',
        name: 'Mua sắm',
        iconToken: 'shopping',
        colorToken: null,
        spentMinor: b(1800000),
        sharePercent: 33,
      ),
      SpendTopCategory(
        id: 'move',
        name: 'Đi lại',
        iconToken: 'transport',
        colorToken: null,
        spentMinor: b(620000),
        sharePercent: 11,
      ),
    ],
  );
}

/// The verdict of the board above: likely over a 15 tr budget.
Pace boardPace({
  PaceLabel? label = PaceLabel.likelyOver,
  int? shortfall,
  List<PaceDue> dues = const [],
  List<PaceExcluded> excluded = const [],
}) => Pace(
  currencyCode: 'VND',
  periodTo: DateTime(2026, 11, 30),
  label: label,
  daysLeft: 20,
  limitMinor: b(15000000),
  spentMinor: b(5400000),
  remainingMinor: b(9600000),
  forecastMinor: b(16200000),
  dailyRegularMinor: b(540000),
  upcomingMinor: b(3200000),
  upcomingCountedMinor: b(0),
  incomeAheadMinor: b(0),
  perDayMinor: b(shortfall == null ? 480000 : 0),
  shortfallMinor: shortfall == null ? null : b(shortfall),
  dues: dues,
  excluded: excluded,
);

SpendingForecastResult boardResult() => SpendingForecastResult(
  currencyCode: 'VND',
  period: boardPeriod,
  forecast: boardForecast(),
);

class FakeSpendingForecastRepository implements SpendingForecastRepository {
  SpendingForecastResult answer = SpendingForecastResult.none;
  AuthFailure? failure;
  int calls = 0;

  @override
  Future<Either<AuthFailure, SpendingForecastResult>> load() async {
    calls++;
    return failure == null ? right(answer) : left(failure!);
  }
}

/// Screen stub: a fixed forecast, load only counts.
class StubSpendForecastViewModel extends SpendForecastViewModel {
  StubSpendForecastViewModel({this.forecast, this.failure});

  @override
  final SpendingForecast? forecast;
  @override
  final AuthFailure? failure;
  @override
  String? get currencyCode => 'VND';
  @override
  SpendForecastPeriod? get period => boardPeriod;
  @override
  bool get loaded => true;
  @override
  bool get loading => false;
  int loads = 0;

  @override
  Future<void> load() async => loads++;
}
