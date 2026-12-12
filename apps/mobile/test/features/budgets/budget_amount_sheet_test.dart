import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/budgets/presentation/widgets/budget_amount_sheet.dart';

void main() {
  Future<BigInt?> type(
    WidgetTester tester,
    int digits,
    List<String> keys,
  ) async {
    BigInt? result;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: Scaffold(
          body: BudgetAmountSheet(
            key: UniqueKey(),
            title: 'Hạn mức',
            digits: digits,
            onDone: (value) => result = value,
          ),
        ),
      ),
    );
    for (final key in keys) {
      await tester.tap(find.bySemanticsLabel(key).last);
      await tester.pump();
    }
    await tester.tap(find.text('Lưu'));
    return result;
  }

  testWidgets('a currency with cents: 3-0-0-0 is 3.000,00, comma works', (
    tester,
  ) async {
    expect(await type(tester, 2, ['3', '0', '0', '0']), BigInt.from(300000));
    expect(find.text('3.000'), findsOneWidget);
    expect(
      await type(tester, 2, ['1', '2', 'Dấu phẩy thập phân', '5']),
      BigInt.from(1250),
    );
    expect(find.text('12,5'), findsOneWidget);
  });

  testWidgets('VND keeps 000 and whole units', (tester) async {
    expect(await type(tester, 0, ['5', '000']), BigInt.from(5000));
  });
}
