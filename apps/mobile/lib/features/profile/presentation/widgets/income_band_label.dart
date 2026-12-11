import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/currency_catalog.dart';
import '../../../../core/money/money_text.dart';
import '../../domain/declared_income.dart';

/// Label of an income band in [currency] (MOB-P6-005). VND bounds in whole
/// millions read "Dưới 5 triệu", "10 – 20 triệu", "Trên 40 triệu"; anything
/// else shows the amounts with the symbol once at the end ("1.000 – 2.500 $"),
/// without decimals when they are zero. An exact amount from before bands
/// shows as money.
String incomeBandLabel(
  S s,
  DeclaredIncome band,
  String currency,
  String locale,
) {
  final digits = CurrencyCatalog.current.digits(currency);
  final symbol = CurrencyCatalog.current.symbol(currency);
  final unit = BigInt.from(10).pow(digits);
  String amount(BigInt minor) => minor % unit == BigInt.zero
      ? formatMoneyText(minor ~/ unit, 0, locale)
      : formatMoneyText(minor, digits, locale);
  if (band.isExact) return '${amount(band.minMinor)} $symbol';
  final max = band.maxMinor;
  if (currency == 'VND') {
    final million = unit * BigInt.from(1000000);
    String? m(BigInt minor) =>
        minor % million == BigInt.zero ? '${minor ~/ million}' : null;
    final minM = m(band.minMinor);
    final maxM = max == null ? null : m(max);
    if (band.minMinor == BigInt.zero && maxM != null) {
      return s.incomeBandUnder(maxM);
    }
    if (max == null && minM != null) return s.incomeBandOver(minM);
    if (minM != null && maxM != null) return s.incomeBandBetween(minM, maxM);
  }
  if (band.minMinor == BigInt.zero && max != null) {
    return s.incomeBandUnderAmount('${amount(max)} $symbol');
  }
  if (max == null) {
    return s.incomeBandOverAmount('${amount(band.minMinor)} $symbol');
  }
  return s.incomeBandRange(amount(band.minMinor), amount(max), symbol);
}
