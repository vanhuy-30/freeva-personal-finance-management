import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/widgets/balances_hidden_scope.dart';
import 'package:mobile/features/debts/presentation/pages/debt_detail_page.dart';
import 'package:mobile/features/debts/presentation/pages/debts_page.dart';
import 'package:mobile/features/installments/presentation/pages/installment_detail_page.dart';
import 'package:mobile/features/loans/presentation/pages/loan_detail_page.dart';
import 'package:mobile/features/recurring/presentation/pages/recurring_page.dart';

import '../../support/no_amounts.dart';
import '../installments/installment_stub.dart';
import '../recurring/recurring_stub.dart';
import '../wallets/d1_stub.dart';
import 'debt_stub.dart';

// "Ẩn số dư": no debt, loan, installment or due amount stays readable.
void main() {
  tearDown(() => getIt.reset());

  Future<void> show(WidgetTester t, Widget app) async {
    t.view.physicalSize = const Size(390, 2000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(app);
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
  }

  Widget hidden(Widget page) => BalancesHiddenScope(hidden: true, child: page);

  for (final (name, page) in const [
    ('debts', DebtsPage()),
    ('lent', DebtDetailPage(debtId: 'tuan')),
    ('borrowed', DebtDetailPage(debtId: 'lan')),
    ('loan', LoanDetailPage(loanId: 'home')),
  ]) {
    testWidgets(name, (t) async {
      final h = (await t.runAsync(() => debtsApp(hidden(page))))!;
      await show(t, h.app);
      expectNoAmounts(t);
    });
  }

  testWidgets('installment plan', (t) async {
    final app = await d1App(
      hidden(const InstallmentDetailPage(planId: 'plan-1')),
      model: StubWalletViewModel(wallets: const []),
      installments: FakeInstallmentUseCases(details: {'plan-1': phonePlan()}),
    );
    await show(t, app);
    expectNoAmounts(t);
  });

  testWidgets('recurring', (t) async {
    final h = (await t.runAsync(
      () => recurringApp(hidden(const RecurringPage())),
    ))!;
    await show(t, h.app);
    h.router.go('/page');
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    expectNoAmounts(t);
  });
}
