import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/home/domain/overview_glance.dart';
import 'package:mobile/features/investments/domain/investment.dart';
import 'package:mobile/features/net_worth/domain/net_worth_history.dart';

import 'fixtures.dart';

NetWorthPoint point(String asOf, int net, {int? invested}) => NetWorthPoint(
  asOf: asOf,
  assetsMinor: b(net),
  liabilitiesMinor: BigInt.zero,
  netWorthMinor: b(net),
  investmentMinor: invested == null ? null : b(invested),
);

void main() {
  group('netWorthChangeBps', () {
    NetWorthSeries series(List<NetWorthPoint> points) => NetWorthSeries(
      window: NetWorthWindow.month,
      currency: 'VND',
      points: points,
    );

    test('compares today with the last day before the month', () {
      final value = netWorthChangeBps(
        series([
          point('2026-10-30', 600),
          point('2026-10-31', 1000),
          point('2026-11-05', 900),
          point('2026-11-10', 1018),
        ]),
        '2026-11-01',
      );
      expect(value, 180);
    });

    test('is null without a base or with a base at or below zero', () {
      expect(netWorthChangeBps(null, '2026-11-01'), isNull);
      expect(
        netWorthChangeBps(
          series([point('2026-11-01', 10), point('2026-11-10', 20)]),
          '2026-11-01',
        ),
        isNull,
      );
      expect(
        netWorthChangeBps(
          series([point('2026-10-31', -5), point('2026-11-10', 20)]),
          '2026-11-01',
        ),
        isNull,
      );
    });
  });

  test('investmentGlance takes the total and the line of one currency', () {
    final summary = InvestmentSummary(
      totals: [
        InvestmentTotal(
          currencyCode: 'VND',
          costBasisMinor: b(100),
          currentValueMinor: b(108),
          unrealizedMinor: b(8),
          unrealizedBps: 800,
          unpricedCount: 0,
        ),
      ],
    );
    final trend = NetWorthSeries(
      window: NetWorthWindow.month,
      currency: 'VND',
      points: [
        point('2026-11-09', 500, invested: 100),
        point('2026-11-10', 510),
        point('2026-11-11', 520, invested: 108),
      ],
    );
    final glance = investmentGlance(summary, trend, 'VND')!;
    expect(glance.valueMinor, b(108));
    expect(glance.unrealizedBps, 800);
    expect(glance.trend, [b(100), b(108)]);
    expect(investmentGlance(summary, trend, 'USD'), isNull);
    expect(investmentGlance(null, trend, 'VND'), isNull);
  });
}
