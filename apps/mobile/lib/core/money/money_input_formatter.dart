import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:intl/number_symbols.dart';

import 'money_text.dart';

/// Groups thousands while typing ("11450000" → "11.450.000" in vi) and keeps
/// at most [minorDigits] after the decimal separator. Text only: amounts are
/// read back with [parseGroupedMoney], never through a double.
class MoneyInputFormatter extends TextInputFormatter {
  MoneyInputFormatter({
    required this.minorDigits,
    required String locale,
    this.allowNegative = false,
  }) : _symbols = NumberFormat.decimalPattern(locale).symbols;

  final int minorDigits;
  final bool allowNegative;
  final NumberSymbols _symbols;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final decimal = _symbols.DECIMAL_SEP;
    final group = _symbols.GROUP_SEP;
    var text = newValue.text;
    final negative = allowNegative && text.trimLeft().startsWith('-');
    final whole = StringBuffer();
    final fraction = StringBuffer();
    var inFraction = false;
    final typed = _typedSeparator(oldValue, newValue);
    for (final (index, char) in text.split('').indexed) {
      if (RegExp(r'[0-9]').hasMatch(char)) {
        (inFraction ? fraction : whole).write(char);
      } else if ((char == decimal || index == typed) &&
          minorDigits > 0 &&
          !inFraction) {
        inFraction = true;
      }
    }
    final digits = whole.toString().replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final grouped = digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => group,
    );
    final cents = fraction.toString();
    text = [
      if (negative) '-',
      grouped,
      if (inFraction)
        '$decimal${cents.length > minorDigits ? cents.substring(0, minorDigits) : cents}',
    ].join();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// Where a typed "," or "." starts the cents, or null. The keyboard's
  /// decimal key follows the phone region, so in another app language it is
  /// the group separator; nobody types groups, so it always means cents.
  int? _typedSeparator(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    final added = _digitCount(text) - _digitCount(oldValue.text);
    final index = newValue.selection.baseOffset - 1;
    if (added < 0 || index < 0) return null;
    if (_separators.hasMatch(text[index])) return index;
    // Fast typing: the keyboard has not seen the regrouped text yet and still
    // sends its own separator after the cents have started.
    final decimal = _symbols.DECIMAL_SEP;
    final lost = oldValue.text.contains(decimal) && !text.contains(decimal);
    if (added == 0 || !lost) return null;
    final last = text.lastIndexOf(_separators);
    return last < 0 ? null : last;
  }

  static final _separators = RegExp('[,.]');

  static int _digitCount(String text) =>
      text.replaceAll(RegExp('[^0-9]'), '').length;
}

/// Minor units from text typed with [MoneyInputFormatter]; null when it is
/// not a number. Empty text is null too: callers decide what empty means.
BigInt? parseGroupedMoney(String text, int minorDigits, String locale) {
  final symbols = NumberFormat.decimalPattern(locale).symbols;
  final plain = text
      .replaceAll(symbols.GROUP_SEP, '')
      .replaceAll(' ', '')
      .replaceAll(' ', '')
      .replaceAll('−', '-');
  if (plain.isEmpty || plain == '-') return null;
  return parseMoneyText(plain, minorDigits, locale);
}
