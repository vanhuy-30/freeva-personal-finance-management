import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/money/money_text.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/server_config/domain/server_config.dart';
import 'package:mobile/features/spend_forecast/data/spending_forecast_repository_impl.dart';
import 'package:mobile/features/spend_forecast/domain/spending_forecast.dart';
import 'package:mobile/features/spend_forecast/presentation/viewmodels/spend_forecast_view_model.dart';
import 'package:mobile/features/spend_forecast/presentation/widgets/spend_forecast_chart_painter.dart';
import 'package:mobile/features/spend_forecast/presentation/widgets/spend_forecast_labels.dart';

import '../auto_suggest/auto_suggest_fakes.dart' show FakeAuth, FakeFlags;

import 'spend_forecast_fakes.dart';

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

  group('forecast label of the chart', () {
    SpendChartGeometry chart({
      required int day,
      required int spent,
      required int forecast,
      int? budget,
    }) => SpendChartGeometry.of(
      SpendingForecast(
        status: SpendForecastStatus.ok,
        daysElapsed: day,
        daysInPeriod: 31,
        spentMinor: b(spent),
        forecastMinor: b(forecast),
        dailyAverageMinor: b(0),
        budgetLimitMinor: budget == null ? null : b(budget),
        overBudgetMinor: null,
        dailyAllowanceMinor: null,
        previousMonthMinor: BigInt.zero,
        cumulative: [
          SpendPoint(date: '2026-12-01', spentMinor: b(0)),
          SpendPoint(date: '2026-12-$day', spentMinor: b(spent)),
        ],
        topCategories: const [],
      ),
      const SpendForecastPeriod(
        from: '2026-12-01',
        to: '2026-12-31',
        today: '2026-12-23',
      ),
      290,
    );

    test('sits under the end point while the dashed line is long', () {
      final g = chart(day: 10, spent: 11400000, forecast: 18000000);
      expect(g.endLabelTop(66), g.end!.dy + 19);
    });

    test('moves above late in the month, when the line would cross it', () {
      final g = chart(
        day: 23,
        spent: 17227500,
        forecast: 23219668,
        budget: 21000000,
      );
      expect(g.endLabelTop(66), g.end!.dy - 20);
    });

    test('above, it stays clear of the budget line', () {
      final g = chart(
        day: 23,
        spent: 17227500,
        forecast: 21000000,
        budget: 23000000,
      );
      expect(g.endLabelTop(66), g.y(b(23000000)) - 15);
    });
  });

  group('labels (vi)', () {
    final s = lookupS(const Locale('vi'));
    String money(BigInt v) => formatMoneyText(v, 0, 'vi');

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
}
