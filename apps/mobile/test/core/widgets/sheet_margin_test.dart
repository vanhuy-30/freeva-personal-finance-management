import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/widgets/freeva_button.dart';
import 'package:mobile/core/widgets/freeva_sheet.dart';
import 'package:mobile/features/home/presentation/widgets/net_worth_parts_sheet.dart';
import 'package:mobile/features/investments/domain/investment.dart';
import 'package:mobile/features/investments/presentation/pages/investment_kind_page.dart';
import 'package:mobile/features/reports/domain/report.dart';

import '../../features/home/fixtures.dart' show b;
import '../../features/investments/investment_stub.dart';
import 'widget_test_app.dart';

// FreevaSheetBody already gives 20 on each side and room for the keyboard; a
// sheet that adds its own ends up indented twice.
void main() {
  tearDown(() => getIt.reset());

  void size(WidgetTester t) {
    t.view.physicalSize = const Size(390, 1200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  testWidgets('"Nợ gồm" sits on the sheet margin', (t) async {
    size(t);
    await t.pumpWidget(
      testApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showNetWorthPartsSheet(
              context,
              assets: false,
              parts: NetWorthParts(
                walletsMinor: b(0),
                lentMinor: b(0),
                investmentsMinor: b(0),
                cardsMinor: b(12400000),
                loansMinor: b(250000000),
                borrowedMinor: b(0),
              ),
              currency: 'VND',
              digits: 0,
              hidden: false,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    final total = t.getRect(find.text('Tổng'));
    expect(total.left, 20 + 16);
  });

  for (final label in const ['Cập nhật giá', 'Bán']) {
    testWidgets('investments: "$label" sits on the sheet margin', (t) async {
      size(t);
      final h = (await t.runAsync(
        () =>
            investmentApp(const InvestmentKindPage(kind: InvestmentKind.gold)),
      ))!;
      await t.pumpWidget(h.app);
      h.router.push('/page');
      await t.pumpAndSettle();
      await t.tap(find.text(label).first);
      await t.pumpAndSettle();
      final button = find.descendant(
        of: find.byType(FreevaSheetBody),
        matching: find.byType(FreevaButton),
      );
      final rect = t.getRect(button.last);
      expect((rect.left, rect.right), (20, 370));
    });
  }
}
