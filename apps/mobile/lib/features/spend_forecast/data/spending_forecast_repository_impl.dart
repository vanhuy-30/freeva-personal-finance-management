import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../auth/data/authorized_api.dart';
import '../../auth/domain/auth_repository.dart';
import '../../budgets/data/pace_json.dart';
import '../../budgets/domain/pace.dart';
import '../domain/spending_forecast.dart';
import '../domain/spending_forecast_repository.dart';

@LazySingleton(as: SpendingForecastRepository)
class SpendingForecastRepositoryImpl implements SpendingForecastRepository {
  SpendingForecastRepositoryImpl(this._api);

  final AuthorizedApi _api;

  @override
  Future<Either<AuthFailure, SpendingForecastResult>> load() async {
    final result = await _api.request('GET', 'spending-forecast');
    return result.fold(left, (json) {
      try {
        return right(parse(json));
      } catch (_) {
        return left(const AuthFailure(AuthError.unavailable));
      }
    });
  }

  /// Parses the response; money stays in minor units as [BigInt].
  static SpendingForecastResult parse(Map<String, dynamic> json) {
    final period = json['period'] as Map<String, dynamic>?;
    final forecast = json['forecast'] as Map<String, dynamic>?;
    return SpendingForecastResult(
      currencyCode: json['currencyCode'] as String?,
      period: period == null
          ? null
          : SpendForecastPeriod(
              from: period['from'] as String,
              to: period['to'] as String,
              today: period['today'] as String,
            ),
      forecast: forecast == null
          ? null
          : _forecast(forecast, parsePace(json['pace'])),
    );
  }

  /// With a [pace], its numbers replace the older ones so every screen says
  /// the same thing.
  static SpendingForecast _forecast(Map<String, dynamic> json, Pace? pace) {
    final status = switch (json['status']) {
      'ok' => SpendForecastStatus.ok,
      'insufficient' => SpendForecastStatus.insufficient,
      final other => throw FormatException('status $other'),
    };
    final limit = pace == null
        ? _maybe(json['budgetLimitMinor'])
        : pace.limitMinor;
    final total = status == SpendForecastStatus.ok && pace != null
        ? pace.forecastMinor
        : _maybe(json['forecastMinor']);
    return SpendingForecast(
      status: status,
      daysElapsed: (json['daysElapsed'] as num).toInt(),
      daysInPeriod: (json['daysInPeriod'] as num).toInt(),
      spentMinor: pace?.spentMinor ?? _money(json['spentMinor']),
      forecastMinor: total,
      dailyAverageMinor:
          pace?.dailyRegularMinor ?? _money(json['dailyAverageMinor']),
      budgetLimitMinor: limit,
      overBudgetMinor: pace == null
          ? _maybe(json['overBudgetMinor'])
          : limit != null && total != null && total > limit
          ? total - limit
          : null,
      dailyAllowanceMinor: pace == null
          ? _maybe(json['dailyAllowanceMinor'])
          : limit == null
          ? null
          : pace.perDayMinor,
      pace: pace,
      previousMonthMinor: _money(json['previousMonthMinor']),
      cumulative: List.unmodifiable([
        for (final raw in json['cumulative'] as List? ?? const [])
          SpendPoint(
            date: (raw as Map<String, dynamic>)['date'] as String,
            spentMinor: _money(raw['spentMinor']),
          ),
      ]),
      topCategories: List.unmodifiable([
        for (final raw in json['topCategories'] as List? ?? const [])
          _top(raw as Map<String, dynamic>),
      ]),
      balance: pace != null
          ? _outlook(pace)
          : json['balance'] == null
          ? null
          : _balance(json['balance'] as Map<String, dynamic>),
    );
  }

  static BalanceOutlook? _outlook(Pace pace) {
    final wallet = pace.walletMinor;
    final end = pace.endMinor;
    if (wallet == null || end == null) return null;
    final out = pace.runsOutOn;
    return BalanceOutlook(
      balanceMinor: wallet,
      incomeAheadMinor: pace.incomeAheadMinor,
      billsAheadMinor: pace.upcomingMinor,
      variableAheadMinor: pace.dailyRegularMinor * BigInt.from(pace.daysLeft),
      endMinor: end,
      endLowMinor: pace.endLowMinor ?? end,
      endHighMinor: pace.endHighMinor ?? end,
      runsOutOn: out?.toIso8601String().substring(0, 10),
    );
  }

  static BalanceOutlook _balance(Map<String, dynamic> json) => BalanceOutlook(
    balanceMinor: _money(json['balanceMinor']),
    incomeAheadMinor: _money(json['incomeAheadMinor']),
    billsAheadMinor: _money(json['billsAheadMinor']),
    variableAheadMinor: _maybe(json['variableAheadMinor']),
    endMinor: _money(json['endMinor']),
    endLowMinor: _money(json['endLowMinor']),
    endHighMinor: _money(json['endHighMinor']),
    runsOutOn: json['runsOutOn'] as String?,
  );

  static SpendTopCategory _top(Map<String, dynamic> json) {
    final category = json['category'] as Map<String, dynamic>;
    return SpendTopCategory(
      id: category['id'] as String,
      name: category['name'] as String,
      iconToken: category['iconToken'] as String?,
      colorToken: category['colorToken'] as String?,
      spentMinor: _money(json['spentMinor']),
      sharePercent: (json['sharePercent'] as num).toInt(),
    );
  }

  static BigInt _money(Object? value) => BigInt.parse(value as String);

  static BigInt? _maybe(Object? value) =>
      value == null ? null : BigInt.parse(value as String);
}
