import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/features/loans/presentation/pages/loan_detail_page.dart';

import 'debt_stub.dart';

void main() {
  tearDown(() => getIt.reset());

  Future<DebtHarness> openSheet(WidgetTester t) async {
    t.view.physicalSize = const Size(390, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final h = (await t.runAsync(
      () => debtsApp(const LoanDetailPage(loanId: 'home')),
    ))!;
    await t.pumpWidget(h.app);
    await t.pumpAndSettle();
    await t.tap(find.text('Ghi lần trả'));
    await t.pumpAndSettle();
    return h;
  }

  testWidgets('MOB-P6-020 a loan payment can be dated yesterday', (t) async {
    final h = await openSheet(t);
    await t.tap(find.text('Hôm nay'));
    await t.pumpAndSettle();
    await t.tap(find.text('Hôm qua'));
    await t.pumpAndSettle();
    await t.tap(find.text('Lưu'));
    await t.pumpAndSettle();
    final today = DateTime.parse('${h.loanModel.today}T00:00:00Z');
    expect(
      h.loans.paid.single.paidOn,
      today
          .subtract(const Duration(days: 1))
          .toIso8601String()
          .substring(0, 10),
    );
  });

  testWidgets('MOB-P6-020 left alone, the payment is dated today', (t) async {
    final h = await openSheet(t);
    await t.tap(find.text('Lưu'));
    await t.pumpAndSettle();
    expect(h.loans.paid.single.paidOn, h.loanModel.today);
  });
}
