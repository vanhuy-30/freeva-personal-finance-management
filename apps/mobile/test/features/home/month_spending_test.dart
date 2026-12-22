import 'package:mobile/features/budgets/domain/pace.dart';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/features/home/presentation/pages/month_spending_page.dart';
import 'package:mobile/features/reports/domain/report.dart';

import '../../core/widgets/widget_test_app.dart' show loadTestFonts;
import 'fixtures.dart';
import 'home_fakes.dart';
import 'home_test_app.dart';

// Goldens render on macOS only.
List<CashflowCategoryRow> _rows() => [
  for (final (id, name, minor, count) in [
    ('food', 'Ăn uống', 3541600, 18),
    ('home', 'Nhà ở', 2236800, 2),
    ('bus', 'Di chuyển', 1677600, 9),
    ('fun', 'Giải trí', 1000000, 4),
    ('gift', 'Quà tặng', 864000, 1),
  ])
    CashflowCategoryRow(
      categoryId: id,
      parentId: null,
      currency: 'VND',
      incomeMinor: BigInt.zero,
      expenseMinor: b(-minor),
      transactionCount: count,
      name: name,
    ),
];

void main() {
  setUpAll(loadTestFonts);
  tearDown(() => getIt.reset());

  Future<void> pump(WidgetTester tester, StubHomeViewModel model) async {
    tester.view.physicalSize = const Size(390, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = (await homeApp(model)) as MaterialApp;
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: app.theme,
        locale: app.locale,
        localizationsDelegates: app.localizationsDelegates,
        supportedLocales: app.supportedLocales,
        home: const MonthSpendingPage(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('with a budget: spent, left, per day, share of the budget', (
    tester,
  ) async {
    await pump(
      tester,
      StubHomeViewModel(
        data: overview(
          flow: month(from: '2026-11-01', to: '2026-11-30', rows: _rows()),
          budget: budgetOf(15000000, 9320000),
          pace: paceOf(spent: 9320000, forecast: 14400000, perDay: 284000),
          loadedAt: DateTime(2026, 11, 10, 9),
        ),
      ),
    );
    expect(find.text('Chi tiêu tháng 11'), findsOneWidget);
    expect(find.text('Đã chi'), findsOneWidget);
    expect(find.text('Còn lại'), findsOneWidget);
    expect(find.text('Nên chi/ngày'), findsOneWidget);
    expect(find.text('284.000 ₫'), findsOneWidget);
    expect(find.text('Đúng nhịp'), findsOneWidget);
    expect(
      find.text('Dự báo cả tháng 14.400.000 ₫, còn dưới ngân sách 600.000 ₫'),
      findsOneWidget,
    );
    expect(find.text('Ngày còn lại'), findsOneWidget);
    expect(find.text('THEO DANH MỤC'), findsOneWidget);
    expect(find.textContaining('% ngân sách'), findsWidgets);
    expect(find.text('Ngân sách tháng này'), findsOneWidget);
    expect(find.text('Lập ngân sách'), findsNothing);
    if (Platform.isMacOS) {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/month_spending_budget.png'),
      );
    }
  });

  testWidgets('without a budget: spending by category and a way to set one', (
    tester,
  ) async {
    await pump(
      tester,
      StubHomeViewModel(data: overview(loadedAt: DateTime(2026, 10, 15, 9))),
    );
    expect(find.text('Chi tiêu tháng 10'), findsOneWidget);
    expect(find.text('Đã chi'), findsOneWidget);
    expect(find.text('Còn lại'), findsNothing);
    expect(find.textContaining('% chi tiêu'), findsWidgets);
    expect(find.text('Chưa có ngân sách tháng này'), findsOneWidget);
    expect(find.text('Lập ngân sách'), findsOneWidget);
    if (Platform.isMacOS) {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/month_spending_no_budget.png'),
      );
    }
  });

  testWidgets('a month without spending says so', (tester) async {
    await pump(
      tester,
      StubHomeViewModel(
        data: overview(
          flow: month(income: 0, expense: 0, rows: const []),
          loadedAt: DateTime(2026, 10, 15, 9),
        ),
      ),
    );
    expect(find.text('Tháng này chưa có khoản chi nào'), findsOneWidget);
    expect(find.text('Lập ngân sách'), findsOneWidget);
  });
  testWidgets('an excluded expense takes no share of the budget', (
    tester,
  ) async {
    await pump(
      tester,
      StubHomeViewModel(
        data: overview(
          flow: month(from: '2026-11-01', to: '2026-11-30', rows: _rows()),
          budget: budgetOf(15000000, 3090000),
          pace: paceOf(
            spent: 3090000,
            excluded: [
              PaceExcluded(
                name: 'Học phí',
                amountMinor: b(6230000),
                date: DateTime(2026, 11, 2),
                categoryId: 'food',
              ),
              PaceExcluded(
                name: 'Đặt cọc',
                amountMinor: b(2236800),
                date: DateTime(2026, 11, 3),
                categoryId: 'home',
              ),
            ],
          ),
          loadedAt: DateTime(2026, 11, 10, 9),
        ),
      ),
    );
    expect(find.textContaining('0% ngân sách'), findsWidgets);
    expect(find.textContaining('24% ngân sách'), findsNothing);
    expect(find.textContaining('15% ngân sách'), findsNothing);
  });
}
