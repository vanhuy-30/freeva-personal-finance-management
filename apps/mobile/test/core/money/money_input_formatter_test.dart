import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/money/money_input_formatter.dart';

String _type(String keys, {required String locale, int digits = 2}) {
  final formatter = MoneyInputFormatter(minorDigits: digits, locale: locale);
  var value = TextEditingValue.empty;
  for (final key in keys.split('')) {
    final text = value.text + key;
    value = formatter.formatEditUpdate(
      value,
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
  }
  return value.text;
}

void main() {
  test('MOB-P6-017 the keyboard follows the phone region, not the app '
      'language: either decimal key starts the cents', () {
    expect(_type('1234,56', locale: 'en'), '1,234.56');
    expect(_type('1234.56', locale: 'en'), '1,234.56');
    expect(_type('1234.56', locale: 'vi'), '1.234,56');
    expect(_type('1234,56', locale: 'vi'), '1.234,56');
    expect(_type('1234,5,6', locale: 'en'), '1,234.56');
  });

  test('without cents a decimal key does nothing', () {
    expect(_type('1234,56', locale: 'en', digits: 0), '123,456');
    expect(_type('1234.56', locale: 'vi', digits: 0), '123.456');
  });

  test('group separators already in the text stay separators', () {
    TextEditingValue at(String text) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    final formatter = MoneyInputFormatter(minorDigits: 2, locale: 'en');
    expect(
      formatter.formatEditUpdate(TextEditingValue.empty, at('12,500')).text,
      '12,500',
    );
    expect(formatter.formatEditUpdate(at('1,234'), at('1,23')).text, '123');
  });

  test('typing faster than the text is regrouped keeps the cents', () {
    TextEditingValue at(String text) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    final formatter = MoneyInputFormatter(minorDigits: 2, locale: 'en');
    String edit(String shown, String sent) =>
        formatter.formatEditUpdate(at(shown), at(sent)).text;
    expect(edit('1,234', '1234,'), '1,234.');
    expect(edit('123', '1234,'), '1,234.');
    expect(edit('1,234.', '1234,5'), '1,234.5');
    expect(edit('1,234.5', '1234,56'), '1,234.56');
  });

  test('deleting never turns a group separator into the cents', () {
    TextEditingValue at(String text) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    final formatter = MoneyInputFormatter(minorDigits: 2, locale: 'en');
    String edit(String shown, String sent) =>
        formatter.formatEditUpdate(at(shown), at(sent)).text;
    expect(edit('1,234.', '1,234'), '1,234');
    expect(edit('1,234.5', '1,234.'), '1,234.');
    expect(edit('12', '1,'), '1');
  });
}
