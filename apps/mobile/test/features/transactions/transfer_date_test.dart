import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/features/transactions/domain/transaction.dart';
import 'package:mobile/features/transactions/presentation/widgets/composer/transaction_composer_screen.dart';

import 'c1_stub.dart';

void main() {
  tearDown(() => getIt.reset());

  // "Chuyển tiền" and "Trả thẻ" share this form.
  testWidgets('MOB-P6-020 a transfer can be dated yesterday', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final model = StubTransactionViewModel();
    await t.pumpWidget(
      await c1App(
        TransactionComposerScreen(
          model: model,
          initialType: TransactionType.transfer,
          toAccountId: 'momo',
        ),
        model: model,
      ),
    );
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.bySemanticsLabel('5').last);
    await t.pump();
    await t.tap(find.bySemanticsLabel('Ngày, Hôm nay'));
    await t.pumpAndSettle();
    await t.tap(find.text('Hôm qua'));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('Ngày, Hôm qua'), findsOneWidget);
    await t.tap(find.textContaining('Lưu').last);
    await t.pumpAndSettle();
    expect(model.saved.single.type, TransactionType.transfer);
    expect(model.saved.single.occurredOn, '2026-10-20');
  });
}
