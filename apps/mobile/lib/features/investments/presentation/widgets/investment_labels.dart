import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/money/quantity.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../domain/investment.dart';

String investmentKindName(S s, InvestmentKind kind) =>
    s.investmentKind(kind.apiValue);

/// Label of the name field, worded for the kind ("Mã cổ phiếu", "Tên quỹ").
String investmentNameLabel(S s, InvestmentKind kind) =>
    s.investmentNameOf(kind.apiValue);

IconData investmentKindIcon(InvestmentKind kind) => switch (kind) {
  InvestmentKind.gold => LucideIcons.coins,
  InvestmentKind.stock => LucideIcons.chartCandlestick,
  InvestmentKind.fund => LucideIcons.layers,
  InvestmentKind.savingsDeposit => LucideIcons.piggyBank,
  InvestmentKind.realEstate => LucideIcons.building2,
  InvestmentKind.crypto => LucideIcons.bitcoin,
};

/// Tile background and glyph colour of a kind, from the theme tints.
(Color, Color) investmentKindTint(FreevaColors c, InvestmentKind kind) =>
    (c.roleInvestBg, c.roleInvest);

/// Slice colour of a kind in the share ring and its legend.
Color investmentKindColor(FreevaColors c, InvestmentKind kind) =>
    switch (kind) {
      InvestmentKind.gold => c.statusWarning,
      InvestmentKind.stock => c.actionPrimary,
      InvestmentKind.fund => c.tintVioletFg,
      InvestmentKind.savingsDeposit => c.tintGreenFg,
      InvestmentKind.realEstate => c.tintBlueFg,
      InvestmentKind.crypto => c.textSecondary,
    };

/// Basis points as a percentage with one decimal, no float: 829 → "8,3%".
/// Rounds half away from zero; the sign is not included.
String investmentPercent(int bps, String locale) {
  final tenths = (bps.abs() + 5) ~/ 10;
  final sep = NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
  return '${tenths ~/ 10}$sep${tenths % 10}%';
}

/// "▲ 8,3%" or "▼ 3,2%"; zero has no arrow.
String investmentPill(int bps, String locale) {
  final text = investmentPercent(bps, locale);
  return bps == 0 ? text : '${bps < 0 ? '▼' : '▲'} $text';
}

/// Profit or loss amount with its sign: "+50.000.000", "−450.000".
String investmentSigned(BigInt minor, int digits, String locale) {
  final sign = minor.isNegative ? '−' : (minor == BigInt.zero ? '' : '+');
  return '$sign${formatMoneyText(minor.abs(), digits, locale)}';
}

/// "7 chỉ" or "0,5 coin": quantity text with its unit.
String investmentQuantityText(S s, BigInt scaled, String unit, String locale) {
  final unitName = s.investmentUnit(unit);
  final number = formatQuantity(scaled, locale);
  return unitName.isEmpty ? number : '$number $unitName';
}

/// "10/09" and "2026" for the date box of a trade.
(String, String) investmentDateBox(String day) =>
    ('${day.substring(8, 10)}/${day.substring(5, 7)}', day.substring(0, 4));

/// Interest rate from basis points without float: 650 → "6,5", 575 →
/// "5,75", 600 → "6".
String depositRateText(int bps, String locale) {
  final sep = NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
  final frac = (bps.abs() % 100)
      .toString()
      .padLeft(2, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  return '${bps ~/ 100}${frac.isEmpty ? '' : '$sep$frac'}';
}

/// Whole days from [today] to [day] (`YYYY-MM-DD`); negative once past.
int daysUntil(String day, String today) =>
    DateTime.utc(
          int.parse(day.substring(0, 4)),
          int.parse(day.substring(5, 7)),
          int.parse(day.substring(8, 10)),
        )
        .difference(
          DateTime.utc(
            int.parse(today.substring(0, 4)),
            int.parse(today.substring(5, 7)),
            int.parse(today.substring(8, 10)),
          ),
        )
        .inDays;

/// "Tiền gửi 12 tháng · 6%/năm": the name of a deposit left unnamed.
String depositAutoName(
  S s,
  String locale, {
  required String start,
  required String? maturity,
  required int rateBps,
}) {
  final days = depositTermDays(start, maturity ?? start);
  final months = (days / 30.4375).round();
  return s.depositAutoName(
    months < 1 ? 1 : months,
    '${depositRateText(rateBps, locale)}%',
  );
}
