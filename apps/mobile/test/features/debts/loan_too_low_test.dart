import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/widgets/freeva_text_field.dart';
import 'package:mobile/features/loans/domain/loan.dart';
import 'package:mobile/features/loans/presentation/pages/loan_detail_page.dart';
import 'package:mobile/features/loans/presentation/pages/loan_editor_page.dart';

import '../home/fixtures.dart' show b;
import 'debt_stub.dart';

void main() {
  tearDown(() => getIt.reset());

  Future<DebtHarness> show(
    WidgetTester t,
    Widget page, {
    List<LoanScheduleRow>? rows,
  }) async {
    t.view.physicalSize = const Size(390, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final h = (await t.runAsync(() => debtsApp(page, loans: [loan()])))!;
    if (rows != null) h.loans.rows = rows;
    await t.pumpWidget(h.app);
    await t.pumpAndSettle();
    return h;
  }

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate((w) => w is FreevaTextField && w.label == label),
    matching: find.byType(TextField),
  );

  test('interest of one period, same rounding as the API', () {
    expect(
      periodInterest(b(210000000), 1200, LoanFrequency.monthly),
      b(2100000),
    );
    expect(periodInterest(b(1000), 950, LoanFrequency.weekly), b(2));
    expect(periodInterest(b(210000000), 0, LoanFrequency.monthly), BigInt.zero);
  });

  testWidgets('the form warns when a payment does not cover the interest', (
    t,
  ) async {
    await show(t, const LoanEditorPage(loanId: 'home'));
    final warning = find.textContaining('chưa hơn tiền lãi mỗi kỳ');
    expect(warning, findsNothing);
    await t.enterText(field('Trả mỗi kỳ'), '2000000');
    await t.pumpAndSettle();
    expect(warning, findsOneWidget);
    expect(find.textContaining('2.100.000'), findsOneWidget);

    await t.enterText(field('Lãi suất'), '6');
    await t.pumpAndSettle();
    expect(warning, findsNothing);
  });

  testWidgets('a loan that never ends says why it has no schedule', (t) async {
    await show(t, const LoanDetailPage(loanId: 'home'), rows: const []);
    expect(find.textContaining('chưa lập được lịch trả'), findsOneWidget);
  });

  testWidgets('a loan with a schedule has no such note', (t) async {
    await show(t, const LoanDetailPage(loanId: 'home'));
    expect(find.textContaining('chưa lập được lịch trả'), findsNothing);
  });
}
