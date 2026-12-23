import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/widgets/freeva_text_field.dart';
import 'package:mobile/features/loans/presentation/pages/loan_detail_page.dart';
import 'package:mobile/features/loans/presentation/pages/loan_editor_page.dart';

import 'debt_stub.dart';

// The decimal key follows the loan's currency: none for VND, one for USD.
void main() {
  tearDown(() => getIt.reset());

  Future<void> show(WidgetTester t, Widget page, String currency) async {
    t.view.physicalSize = const Size(390, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final h = (await t.runAsync(
      () => debtsApp(page, loans: [loan(currency: currency)]),
    ))!;
    await t.pumpWidget(h.app);
    await t.pumpAndSettle();
  }

  bool? decimalKey(WidgetTester t, String label) => t
      .widget<FreevaTextField>(
        find.byWidgetPredicate((w) => w is FreevaTextField && w.label == label),
      )
      .keyboardType
      ?.decimal;

  for (final (currency, decimal) in const [('VND', false), ('USD', true)]) {
    testWidgets('$currency loan form', (t) async {
      await show(t, const LoanEditorPage(loanId: 'home'), currency);
      for (final label in ['Số vay ban đầu', 'Còn nợ', 'Trả mỗi kỳ']) {
        expect(decimalKey(t, label), decimal, reason: label);
      }
    });

    testWidgets('$currency loan payment', (t) async {
      await show(t, const LoanDetailPage(loanId: 'home'), currency);
      await t.tap(find.text('Ghi lần trả'));
      await t.pumpAndSettle();
      for (final label in ['Tiền gốc', 'Tiền lãi']) {
        expect(decimalKey(t, label), decimal, reason: label);
      }
    });
  }
}
