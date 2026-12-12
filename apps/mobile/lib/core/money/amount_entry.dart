import 'package:intl/intl.dart';

import 'money_text.dart';

/// What was typed on the amount keypad, in whole units like a calculator:
/// 2-0-0 is 200. A currency with cents also has a comma key; the part after
/// it takes at most that currency's minor digits (owner, 12/12).
class AmountEntry {
  const AmountEntry({this.whole = '', this.fraction});

  /// The typed form of a stored amount: "12,50" for 1250 cents, "12" when
  /// the cents are zero.
  factory AmountEntry.fromMinor(BigInt minor, int digits) {
    if (minor <= BigInt.zero) return const AmountEntry();
    final text = minor.toString().padLeft(digits + 1, '0');
    final split = text.length - digits;
    final whole = text.substring(0, split);
    final cents = text.substring(split);
    final zero = cents.replaceAll('0', '').isEmpty;
    return AmountEntry(whole: whole, fraction: zero ? null : cents);
  }

  /// At most this many digits in all, whole and cents together.
  static const maxDigits = 13;

  /// Digits before the comma, no leading zero; empty for none.
  final String whole;

  /// Digits after the comma; null until the comma is typed.
  final String? fraction;

  bool get isEmpty => whole.isEmpty && fraction == null;

  /// Takes "0"–"9", "000" or "," for a currency with [digits] minor digits.
  AmountEntry type(String keys, int digits) {
    if (keys == ',') {
      if (digits == 0 || fraction != null) return this;
      return AmountEntry(whole: whole, fraction: '');
    }
    if (fraction != null) {
      final room = digits - fraction!.length;
      if (room <= 0) return this;
      final next = fraction! + keys.substring(0, keys.length.clamp(0, room));
      return AmountEntry(whole: whole, fraction: next);
    }
    final next = '$whole$keys'.replaceFirst(RegExp(r'^0+'), '');
    if (next.length + digits > maxDigits) return this;
    return AmountEntry(whole: next);
  }

  AmountEntry backspace() {
    final f = fraction;
    if (f != null) {
      return AmountEntry(
        whole: whole,
        fraction: f.isEmpty ? null : f.substring(0, f.length - 1),
      );
    }
    if (whole.isEmpty) return this;
    return AmountEntry(whole: whole.substring(0, whole.length - 1));
  }

  /// The amount in minor units; cents past [digits] are dropped.
  BigInt minor(int digits) {
    final f = (fraction ?? '').padRight(digits, '0').substring(0, digits);
    return BigInt.parse('${whole.isEmpty ? '0' : whole}$f');
  }

  /// "12.345", "12,", "12,5" as typed; "0,00" style when nothing is typed.
  String display(String locale, int digits) {
    if (isEmpty) return formatMoneyText(BigInt.zero, digits, locale);
    final symbols = NumberFormat.decimalPattern(locale).symbols;
    final grouped = (whole.isEmpty ? '0' : whole).replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => symbols.GROUP_SEP,
    );
    final f = fraction;
    if (f == null || digits == 0) return grouped;
    final cut = f.length > digits ? f.substring(0, digits) : f;
    return '$grouped${symbols.DECIMAL_SEP}$cut';
  }
}
