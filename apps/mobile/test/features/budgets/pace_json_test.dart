import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/budgets/data/pace_json.dart';

Map<String, dynamic> _json([Map<String, dynamic> extra = const {}]) => {
  'currencyCode': 'VND',
  'period': {'from': '2026-11-01', 'to': '2026-11-30'},
  'label': 'short',
  'daysLeft': 20,
  'spentMinor': '11400000',
  'forecastMinor': '18000000',
  'dailyRegularMinor': '330000',
  'upcomingMinor': '3200000',
  'upcomingCountedMinor': '0',
  'shortfallMinor': '1200000',
  'incomeAheadMinor': '0',
  'dues': <Object>[],
  'excluded': <Object>[],
  ...extra,
};

void main() {
  test('reads the expected shortfall', () {
    final shortfall = parsePace(
      _json({
        'expectedShortfall': {
          'on': '2026-11-30',
          'amountMinor': '7800000',
          'duesMinor': '3200000',
          'incomeMinor': '0',
          'dailyMinor': '6600000',
          'days': 20,
        },
      }),
    )!.expectedShortfall!;
    expect(shortfall.on, DateTime(2026, 11, 30));
    expect(shortfall.amountMinor, BigInt.from(7800000));
    expect(shortfall.duesMinor, BigInt.from(3200000));
    expect(shortfall.dailyMinor, BigInt.from(6600000));
    expect(shortfall.days, 20);
  });

  test('an older server without it still gives a pace', () {
    final pace = parsePace(_json());
    expect(pace, isNotNull);
    expect(pace!.expectedShortfall, isNull);
  });
}
