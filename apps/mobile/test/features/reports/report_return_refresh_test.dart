import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/budgets/domain/budget_use_cases.dart';
import 'package:mobile/features/reports/presentation/pages/report_page.dart';

import 'f1_stub.dart';

void main() {
  tearDown(() => getIt.reset());

  testWidgets('coming back to Báo cáo after recording reloads the totals', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cases = StubReportCases();
    await f1App(const SizedBox(), cases: cases);
    final router = GoRouter(
      initialLocation: '/reports',
      routes: [
        GoRoute(path: '/reports', builder: (_, _) => const ReportPage()),
        GoRoute(
          path: '/record',
          builder: (_, _) => const Scaffold(body: Text('record')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('vi'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
    final budget = getIt<BudgetUseCases>() as NoBudget;
    expect(cases.cashflowCalls, 1);
    expect(budget.calls, 1);

    router.push('/record');
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(cases.cashflowCalls, 2);
    // The budget card shows the same spending, so it reloads with the totals.
    expect(budget.calls, 2);
  });
}
