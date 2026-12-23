import '../../../core/money/currency_catalog.dart';

/// MOB-P6-017: the currency picked for a new account, from where the phone is.
/// The time zone comes first: it follows the place, while many phones in
/// Vietnam keep the US region. Only a currency in [catalog] is ever picked;
/// otherwise its default.
String localCurrency(
  CurrencyCatalog catalog, {
  String? timeZone,
  String? region,
}) {
  final zone = timeZone ?? '';
  final guesses = [
    zone.startsWith('Australia/') ? 'AUD' : _byZone[zone],
    _byRegion[region?.toUpperCase()],
  ];
  for (final code in guesses) {
    if (code != null && catalog.find(code) != null) return code;
  }
  return catalog.defaultCode;
}

Map<String, String> _invert(Map<String, String> places) => {
  for (final MapEntry(key: code, value: names) in places.entries)
    for (final name in names.split(' ')) name: code,
};

final _byZone = _invert({
  'VND': 'Asia/Ho_Chi_Minh Asia/Saigon',
  'USD':
      'America/New_York America/Detroit America/Chicago America/Denver '
      'America/Phoenix America/Los_Angeles America/Anchorage Pacific/Honolulu',
  'EUR':
      'Europe/Amsterdam Europe/Andorra Europe/Athens Europe/Berlin '
      'Europe/Bratislava Europe/Brussels Europe/Dublin Europe/Helsinki '
      'Europe/Lisbon Europe/Ljubljana Europe/Luxembourg Europe/Madrid '
      'Europe/Malta Europe/Monaco Europe/Paris Europe/Riga Europe/Rome '
      'Europe/Tallinn Europe/Vienna Europe/Vilnius Europe/Zagreb '
      'Asia/Nicosia Atlantic/Canary',
  'JPY': 'Asia/Tokyo',
  'GBP': 'Europe/London',
  'CNY': 'Asia/Shanghai Asia/Chongqing Asia/Harbin Asia/Urumqi',
  'CHF': 'Europe/Zurich',
  'CAD':
      'America/Toronto America/Montreal America/Vancouver America/Edmonton '
      'America/Winnipeg America/Halifax America/Regina America/St_Johns',
  'HKD': 'Asia/Hong_Kong',
  'SGD': 'Asia/Singapore',
  'INR': 'Asia/Kolkata Asia/Calcutta',
  'KRW': 'Asia/Seoul',
  'SEK': 'Europe/Stockholm',
  'MXN':
      'America/Mexico_City America/Monterrey America/Tijuana America/Cancun '
      'America/Merida America/Hermosillo America/Chihuahua America/Mazatlan',
  'NZD': 'Pacific/Auckland',
  'NOK': 'Europe/Oslo',
  'TWD': 'Asia/Taipei',
  'BRL':
      'America/Sao_Paulo America/Bahia America/Fortaleza America/Recife '
      'America/Belem America/Manaus America/Cuiaba America/Campo_Grande',
  'ZAR': 'Africa/Johannesburg',
  'PLN': 'Europe/Warsaw',
  'THB': 'Asia/Bangkok',
});

final _byRegion = _invert({
  'VND': 'VN',
  'USD': 'US PR',
  'EUR': 'AD AT BE CY DE EE ES FI FR GR HR IE IT LT LU LV MC MT NL PT SI SK',
  'JPY': 'JP',
  'GBP': 'GB',
  'CNY': 'CN',
  'CHF': 'CH LI',
  'AUD': 'AU',
  'CAD': 'CA',
  'HKD': 'HK',
  'SGD': 'SG',
  'INR': 'IN',
  'KRW': 'KR',
  'SEK': 'SE',
  'MXN': 'MX',
  'NZD': 'NZ',
  'NOK': 'NO',
  'TWD': 'TW',
  'BRL': 'BR',
  'ZAR': 'ZA',
  'PLN': 'PL',
  'THB': 'TH',
});
