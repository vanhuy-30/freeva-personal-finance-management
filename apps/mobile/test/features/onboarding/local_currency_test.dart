import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/money/currency_catalog.dart';
import 'package:mobile/features/onboarding/domain/local_currency.dart';

import '../../support/server_config_fixture.dart';

void main() {
  const catalog = CurrencyCatalog(testCurrencies);
  String pick({String? zone, String? region, CurrencyCatalog from = catalog}) =>
      localCurrency(from, timeZone: zone, region: region);

  test('the time zone wins over the region: phones in Vietnam are often set '
      'to the US region', () {
    expect(pick(zone: 'Asia/Ho_Chi_Minh', region: 'US'), 'VND');
    expect(pick(zone: 'Asia/Saigon', region: 'US'), 'VND');
  });

  test('without a known zone the region decides', () {
    expect(pick(region: 'JP'), 'JPY');
    expect(pick(zone: 'Etc/UTC', region: 'DE'), 'EUR');
    expect(pick(region: 'us'), 'USD');
  });

  test('a place the server has no currency for gets the server default', () {
    expect(pick(), 'VND');
    expect(pick(zone: 'Asia/Jakarta', region: 'ID'), 'VND');
    const few = CurrencyCatalog([
      CurrencyInfo(code: 'USD', minorDigits: 2),
      CurrencyInfo(code: 'VND', minorDigits: 0, isDefault: true),
    ]);
    expect(pick(zone: 'Asia/Tokyo', region: 'JP', from: few), 'VND');
  });

  test('every currency offered can be picked from its own zone and region', () {
    const places = {
      'VND': ('Asia/Ho_Chi_Minh', 'VN'),
      'USD': ('America/New_York', 'US'),
      'EUR': ('Europe/Paris', 'FR'),
      'JPY': ('Asia/Tokyo', 'JP'),
      'GBP': ('Europe/London', 'GB'),
      'CNY': ('Asia/Shanghai', 'CN'),
      'CHF': ('Europe/Zurich', 'CH'),
      'AUD': ('Australia/Sydney', 'AU'),
      'CAD': ('America/Toronto', 'CA'),
      'HKD': ('Asia/Hong_Kong', 'HK'),
      'SGD': ('Asia/Singapore', 'SG'),
      'INR': ('Asia/Kolkata', 'IN'),
      'KRW': ('Asia/Seoul', 'KR'),
      'SEK': ('Europe/Stockholm', 'SE'),
      'MXN': ('America/Mexico_City', 'MX'),
      'NZD': ('Pacific/Auckland', 'NZ'),
      'NOK': ('Europe/Oslo', 'NO'),
      'TWD': ('Asia/Taipei', 'TW'),
      'BRL': ('America/Sao_Paulo', 'BR'),
      'ZAR': ('Africa/Johannesburg', 'ZA'),
      'PLN': ('Europe/Warsaw', 'PL'),
      'THB': ('Asia/Bangkok', 'TH'),
    };
    expect(places.keys, testCurrencies.map((c) => c.code));
    for (final MapEntry(key: code, value: (zone, region)) in places.entries) {
      expect(pick(zone: zone), code, reason: zone);
      expect(pick(region: region), code, reason: region);
    }
  });
}
