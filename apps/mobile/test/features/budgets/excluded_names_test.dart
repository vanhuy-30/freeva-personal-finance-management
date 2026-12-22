import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/balances_hidden_scope.dart';
import 'package:mobile/features/budgets/domain/pace.dart';
import 'package:mobile/features/budgets/presentation/widgets/budget_progress_card.dart';

import '../home/fixtures.dart';

void main() {
  testWidgets('the report card names what is left out of the budget', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('vi'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: Scaffold(
          body: BalancesHiddenScope(
            hidden: true,
            child: BudgetProgressCard(
              summary: budgetOf(15000000, 5400000),
              minorDigits: 0,
              title: 'Ngân sách',
              pace: paceOf(
                excluded: [
                  PaceExcluded(
                    name: 'Học phí',
                    amountMinor: b(6230000),
                    date: DateTime(2026, 11, 2),
                  ),
                  PaceExcluded(
                    name: 'Tiền cọc',
                    amountMinor: b(2000000),
                    date: DateTime(2026, 11, 25),
                    ruleId: 'r',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(
      find.text('Học phí 6.230.000 không tính vào ngân sách'),
      findsOneWidget,
    );
    expect(
      find.text('Tiền cọc •••••• không tính vào ngân sách'),
      findsOneWidget,
    );
  });
}
