import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/widgets/amount_keypad.dart';

void main() {
  Future<List<String>> pumpKeys(
    WidgetTester tester, {
    required bool decimal,
  }) async {
    final typed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: Scaffold(
          body: AmountKeypad(
            decimal: decimal,
            onDigits: typed.add,
            onDelete: () {},
          ),
        ),
      ),
    );
    return typed;
  }

  testWidgets('a currency with cents gets the comma in place of 000', (
    tester,
  ) async {
    final typed = await pumpKeys(tester, decimal: true);
    expect(find.text('000'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Dấu phẩy thập phân'));
    expect(typed, [',']);
    expect(find.text(','), findsOneWidget);
  });

  testWidgets('a currency without cents keeps 000', (tester) async {
    final typed = await pumpKeys(tester, decimal: false);
    await tester.tap(find.text('000'));
    expect(typed, ['000']);
  });
}
