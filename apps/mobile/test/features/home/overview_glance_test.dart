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
  group('netWorthChange', () {
    NetWorthChange? change(int? before, int now) => netWorthChange(
      NetWorthSeries(
        window: NetWorthWindow.month,
        currency: 'VND',
        points: [
          if (before != null) point('2026-10-31', before),
          point('2026-11-05', 900),
          point('2026-11-10', now),
        ],
      ),
      '2026-11-01',
    );

    test('compares today with the last day before the month', () {
      expect(change(1000, 1018), (minor: b(18), bps: 180));
      expect(change(1000, 900), (minor: b(-100), bps: -1000));
    });

    test('is null without a day before the month or when that was zero', () {
      expect(netWorthChange(null, '2026-11-01'), isNull);
      expect(change(null, 20), isNull);
      expect(change(0, 20), isNull);
    });

    test('MOB-P6-022 says nothing for a change that reads 0,0%', () {
      expect(change(1000, 1000), isNull);
      expect(change(1000000, 1000400), isNull);
      expect(change(1000000, 1000500), (minor: b(500), bps: 5));
    });

    test('MOB-P6-022 gives the amount alone when a percent says nothing', () {
      expect(change(100, -1277), (minor: b(-1377), bps: null));
      expect(change(-5, 20), (minor: b(25), bps: null));
      expect(change(10, 110), (minor: b(100), bps: null));
      expect(change(10, 109), (minor: b(99), bps: 99000));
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
