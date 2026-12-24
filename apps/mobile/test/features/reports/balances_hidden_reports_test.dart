import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/reports/domain/category_detail.dart';
import 'package:mobile/features/reports/domain/report_breakdown.dart';
import 'package:mobile/features/reports/presentation/pages/report_breakdown_page.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/widgets/balances_hidden_scope.dart';
import 'package:mobile/features/reports/presentation/pages/report_page.dart';

import 'f1_stub.dart';

// "Ẩn số dư" on Báo cáo: income, savings and balances go; spending stays.
void main() {
  tearDown(() => getIt.reset());

  Future<void> show(WidgetTester t) async {
    t.view.physicalSize = const Size(390, 2600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      await f1App(const BalancesHiddenScope(hidden: true, child: ReportPage())),
    );
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
  }

  void gone(WidgetTester t, List<String> secrets) {
    final handle = t.ensureSemantics();
    for (final secret in secrets) {
      final text = RegExp(RegExp.escape(secret));
      expect(
        find.textContaining(text, findRichText: true),
        findsNothing,
        reason: secret,
      );
      expect(find.bySemanticsLabel(text), findsNothing, reason: secret);
    }
    handle.dispose();
  }

  testWidgets('month: only spending stays readable', (t) async {
    await show(t);
    gone(t, [
      '18.500.000',
      '9.180.000',
      '48.250.000',
      '18,5tr',
      '9,18tr',
      '3.600.000',
      '1.350.000',
    ]);
    expect(find.textContaining('9.320.000'), findsWidgets);
  });

  testWidgets('income breakdown is masked', (t) async {
    await show(t);
    await t.tap(find.text('Thu'));
    await t.pump(const Duration(milliseconds: 400));
    gone(t, ['18.500.000', '18,5tr']);
  });

  testWidgets('wallets: balances and money in are masked', (t) async {
    await show(t);
    await t.tap(find.text('Ví'));
    await t.pump(const Duration(milliseconds: 400));
    gone(t, ['18.500.000']);
  });

  testWidgets('the full breakdown compares with the period before', (t) async {
    final before = await StubReportCases().loadPrevious(october().period);
    await t.pumpWidget(
      await f1App(
        ReportBreakdownPage(
          args: BreakdownPageArgs(
            report: october(),
            previous: before.getOrElse(() => throw StateError('no report')),
            currency: 'VND',
            digits: 0,
            kind: BreakdownKind.expense,
          ),
        ),
      ),
    );
    await t.pump();
    expect(find.textContaining('so với 01/09 – 21/09'), findsOneWidget);
  });
}
