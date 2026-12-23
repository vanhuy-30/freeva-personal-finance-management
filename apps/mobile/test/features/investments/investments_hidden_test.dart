import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/widgets/balances_hidden_scope.dart';
import 'package:mobile/features/goals/presentation/pages/goal_detail_page.dart';
import 'package:mobile/features/goals/presentation/pages/goals_page.dart';
import 'package:mobile/features/investments/domain/investment.dart';
import 'package:mobile/features/investments/presentation/pages/deposit_page.dart';
import 'package:mobile/features/investments/presentation/pages/investment_kind_page.dart';
import 'package:mobile/features/investments/presentation/pages/investments_page.dart';
import 'package:mobile/features/investments/presentation/pages/trade_page.dart';

import '../../support/no_amounts.dart';
import '../goals/goal_stub.dart';
import 'investment_stub.dart';

// "Ẩn số dư": no investment or goal amount stays readable.
void main() {
  tearDown(() => getIt.reset());

  Widget hidden(Widget page) => BalancesHiddenScope(hidden: true, child: page);

  Future<void> settle(WidgetTester t) async {
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
  }

  void tall(WidgetTester t) {
    t.view.physicalSize = const Size(390, 2000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  for (final (name, page) in const [
    ('investments', InvestmentsPage()),
    ('gold', InvestmentKindPage(kind: InvestmentKind.gold)),
    ('deposit', DepositPage(id: 'dep')),
    ('trade', TradePage(id: 'g1', tradeId: 'b1')),
  ]) {
    testWidgets(name, (t) async {
      tall(t);
      final h = (await t.runAsync(() => investmentApp(hidden(page))))!;
      await t.pumpWidget(h.app);
      h.router.push('/page');
      await settle(t);
      expectNoAmounts(t);
    });
  }

  for (final (name, page) in const [
    ('goals', GoalsPage()),
    ('goal', GoalDetailPage(goalId: 'home')),
  ]) {
    testWidgets(name, (t) async {
      tall(t);
      final h = (await t.runAsync(() => goalsApp(hidden(page))))!;
      await t.pumpWidget(h.app);
      await settle(t);
      expectNoAmounts(t);
    });
  }
}
