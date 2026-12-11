import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/money/currency_catalog.dart';
import 'package:mobile/features/profile/domain/declared_income.dart';
import 'package:mobile/features/profile/presentation/widgets/income_band_label.dart';

import '../../support/server_config_fixture.dart';

void main() {
  final s = lookupS(const Locale('vi'));
  setUp(() => CurrencyCatalog.current = const CurrencyCatalog(testCurrencies));

  String label(String currency, int min, [int? max, bool exact = false]) =>
      incomeBandLabel(
        s,
        DeclaredIncome(
          minMinor: BigInt.from(min),
          maxMinor: exact
              ? BigInt.from(min)
              : max == null
              ? null
              : BigInt.from(max),
        ),
        currency,
        'vi',
      );

  test('MOB-P6-005 VND whole millions keep "triệu"', () {
    expect(label('VND', 10000000, 20000000), '10 – 20 triệu');
    expect(label('VND', 0, 5000000), 'Dưới 5 triệu');
    expect(label('VND', 40000000), 'Trên 40 triệu');
    expect(label('VND', 7500000, 10000000), '7.500.000 – 10.000.000 ₫');
  });

  test('MOB-P6-005 other currencies show the amount and the symbol once', () {
    expect(label('USD', 0, 100000), r'Dưới 1.000 $');
    expect(label('USD', 100000, 250000), r'1.000 – 2.500 $');
    expect(label('USD', 1000000), r'Trên 10.000 $');
    // KRW has no decimals but is never "triệu".
    expect(label('KRW', 2000000, 3000000), '2.000.000 – 3.000.000 ₩');
    expect(label('JPY', 800000), 'Trên 800.000 ¥');
    // A band from before bands (exact amount) keeps its cents.
    expect(label('USD', 123456, null, true), r'1.234,56 $');
  });
}
