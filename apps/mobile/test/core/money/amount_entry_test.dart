import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/money/amount_entry.dart';

void main() {
  AmountEntry typed(List<String> keys, {int digits = 2}) {
    var e = const AmountEntry();
    for (final k in keys) {
      e = e.type(k, digits);
    }
    return e;
  }

  BigInt b(int v) => BigInt.from(v);

  test('whole units like a calculator: 2-0-0 is 200', () {
    expect(typed(['2', '0', '0']).minor(2), b(20000));
    expect(typed(['2', '0', '0'], digits: 0).minor(0), b(200));
    expect(typed(['6', '5', '000'], digits: 0).minor(0), b(65000));
  });

  test('the comma starts the part after it, up to the currency digits', () {
    final e = typed(['1', '2', ',', '5']);
    expect(e.minor(2), b(1250));
    expect(e.display('vi', 2), '12,5');
    expect(typed(['1', '2', ',', '5', '0', '7']).minor(2), b(1250));
    expect(typed([',', '5']).display('vi', 2), '0,5');
    expect(typed(['1', ',', ',']).display('vi', 2), '1,');
    expect(typed(['1', '2', ',']).display('en', 2), '12.');
  });

  test('no comma and no 000 tricks for a currency without cents', () {
    expect(typed(['5', ','], digits: 0).minor(0), b(5));
  });

  test('leading zeros drop, the whole part groups', () {
    expect(typed(['0', '0', '0']).isEmpty, isTrue);
    expect(typed(['1', '2', '3', '4', '5']).display('vi', 2), '12.345');
  });

  test('backspace takes the last key back, comma included', () {
    var e = typed(['1', '2', ',', '5']);
    e = e.backspace();
    expect(e.display('vi', 2), '12,');
    e = e.backspace();
    expect(e.display('vi', 2), '12');
    e = e.backspace().backspace();
    expect(e.isEmpty, isTrue);
  });

  test('an existing amount becomes its typed form', () {
    expect(AmountEntry.fromMinor(b(1250), 2).display('vi', 2), '12,50');
    expect(AmountEntry.fromMinor(b(1200), 2).display('vi', 2), '12');
    expect(AmountEntry.fromMinor(b(65000), 0).display('vi', 0), '65.000');
    expect(AmountEntry.fromMinor(b(0), 2).isEmpty, isTrue);
  });

  test('at most 13 digits in all', () {
    var e = const AmountEntry();
    for (var i = 0; i < 20; i++) {
      e = e.type('9', 2);
    }
    expect(e.minor(2).toString().length, 13);
  });
}
