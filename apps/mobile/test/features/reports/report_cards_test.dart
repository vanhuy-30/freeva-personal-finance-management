import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/reports/domain/category_detail.dart';
import 'package:mobile/features/reports/presentation/pages/report_breakdown_page.dart';
import 'package:mobile/features/reports/presentation/pages/report_page.dart';
import 'package:mobile/features/reports/presentation/viewmodels/report_view_model.dart';

import 'f1_stub.dart';

void _tall(WidgetTester t, {Size size = const Size(390, 2600)}) {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

/// The report page at 21/10/2026 with [cases] and, when given, a [budget].
Future<void> _open(
  WidgetTester t, {
  StubReportCases? cases,
  MonthBudget? budget,
  String? on,
  double scale = 1,
  Size size = const Size(390, 2600),
}) async {
  _tall(t, size: size);
  // A second call in one test starts from a page that was never open.
  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(
    await f1App(
      ReportPage(on: on),
      cases: cases,
      budget: budget,
      scale: scale,
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  tearDown(() => getIt.reset());

  group('totals card', () {
    testWidgets('says Tổng thu nhập and Tổng chi tiêu, without a minus', (
      t,
    ) async {
      await _open(t);
      expect(find.text('Tổng thu nhập'), findsOneWidget);
      expect(find.text('Tổng chi tiêu'), findsOneWidget);
      expect(find.text('18.500.000'), findsOneWidget);
      expect(find.text('9.320.000'), findsOneWidget);
      expect(find.textContaining('−9.320.000'), findsNothing);
      expect(find.text('Tiết kiệm (thu − chi)'), findsOneWidget);
      expect(find.text('9.180.000'), findsOneWidget);
      expect(find.text('Tổng số dư ví'), findsOneWidget);
      expect(find.text('48.250.000'), findsOneWidget);
      expect(find.text('Chi trung bình/ngày'), findsOneWidget);
      expect(find.text('443.810'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('compares each figure with the month before', (t) async {
      await _open(t);
      // September: 17,0m in, 9,9m out, 39,07m in the wallets.
      expect(
        find.textContaining('8,8%', findRichText: true),
        findsOneWidget,
      ); // income
      expect(
        find.textContaining('5,9%', findRichText: true),
        findsNWidgets(2),
      ); // spending and its daily average, over the same 21 days
      expect(
        find.textContaining('29,3%', findRichText: true),
        findsOneWidget,
      ); // saving
      expect(
        find.textContaining('23,5%', findRichText: true),
        findsOneWidget,
      ); // wallets
      expect(
        find.textContaining('7,9 điểm', findRichText: true),
        findsOneWidget,
      ); // savings rate
      expect(find.text('49,6%'), findsOneWidget); // the ring
      expect(find.text('so cùng kỳ'), findsNWidgets(4));
      expect(find.text('so đầu tháng'), findsOneWidget);
      expect(find.text('So với 21 ngày đầu tháng 9'), findsOneWidget);
      expect(
        find.textContaining(
          'Cùng kỳ tháng 9 (21 ngày): 9.900.000',
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('a custom range shows the figures and no comparison', (
      t,
    ) async {
      await _open(t);
      final model = getIt<ReportViewModel>();
      await model.applyRange('2026-10-06', '2026-10-19');
      await t.pumpAndSettle();
      expect(find.text('18.500.000'), findsOneWidget);
      expect(find.text('9.180.000'), findsOneWidget);
      expect(
        find.text('49,6%'),
        findsOneWidget,
      ); // the ring is not a comparison
      for (final change in ['8,8%', '5,9%', '29,3%', '23,5%']) {
        expect(
          find.textContaining(change, findRichText: true),
          findsNothing,
          reason: change,
        );
      }
      expect(find.textContaining('so cùng kỳ'), findsNothing);
      expect(find.text('14 ngày'), findsOneWidget);
      expect(find.textContaining('So với'), findsNothing);
      expect(find.textContaining('điểm'), findsNothing);
      // The budget is the month's.
      expect(find.text('Đặt ngân sách tháng'), findsNothing);
    });
  });

  group('cash flow card', () {
    testWidgets('draws the running total and names the extremes', (t) async {
      await _open(t);
      expect(find.text('Dòng tiền trong tháng'), findsOneWidget);
      expect(find.text('Thu − chi, cộng dồn'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Dòng tiền ròng cộng dồn')),
        findsOneWidget,
      );
      expect(find.text('Thu lớn nhất · 05/10'), findsOneWidget);
      expect(find.text('+18.500.000'), findsOneWidget);
      expect(find.text('Chi lớn nhất · 21/10'), findsOneWidget);
      expect(find.text('−1.450.000'), findsOneWidget);
    });

    testWidgets('a period with no income or spending says so', (t) async {
      await _open(t, cases: StubReportCases(flowEmpty: true));
      expect(find.text('Dòng tiền trong tháng'), findsOneWidget);
      expect(find.text('Chưa có thu chi trong kỳ này'), findsOneWidget);
      expect(find.textContaining('cộng dồn'), findsNothing);
      expect(find.textContaining('Thu lớn nhất'), findsNothing);
    });

    testWidgets('a cash flow that could not load hides only its card', (
      t,
    ) async {
      await _open(t, cases: StubReportCases(flowFails: true));
      expect(find.text('Dòng tiền trong tháng'), findsNothing);
      expect(find.text('Xu hướng chi'), findsOneWidget);
      expect(find.text('Tổng thu nhập'), findsOneWidget);
    });
  });

  group('debt and investments', () {
    testWidgets('are one closed row each, opened by a tap', (t) async {
      await _open(t);
      expect(find.text('Nợ và vay'), findsOneWidget);
      expect(find.text('Dư nợ thay đổi'), findsOneWidget);
      expect(find.textContaining('−3.600.000'), findsOneWidget);
      expect(find.text('Đầu tư'), findsOneWidget);
      expect(find.text('Lãi/lỗ trong tháng'), findsOneWidget);
      expect(find.textContaining('−1.350.000'), findsOneWidget);
      expect(find.text('Đã trả trong kỳ'), findsNothing);
      expect(find.text('Đầu tư thêm'), findsNothing);

      await t.tap(find.text('Nợ và vay'));
      await t.pumpAndSettle();
      expect(find.text('Đang giảm'), findsOneWidget);
      expect(find.text('Đã trả trong kỳ'), findsOneWidget);
      expect(find.text('6.700.000'), findsOneWidget);
      expect(find.text('Vay và dùng thẻ thêm'), findsOneWidget);
      expect(find.text('3.100.000'), findsOneWidget);
      expect(
        find.text('Sắp phải trả: 5.200.000 ₫ khoản vay vào 05/11'),
        findsOneWidget,
      );
      expect(find.text('Trong tháng 10'), findsOneWidget);
      expect(find.text('Đầu tư thêm'), findsNothing);

      await t.tap(find.text('Đầu tư'));
      await t.pumpAndSettle();
      expect(find.text('▼ 0,9%'), findsOneWidget);
      expect(find.text('Đầu tư thêm'), findsOneWidget);
      expect(find.text('Đã rút hoặc bán'), findsOneWidget);
      expect(find.text('Chi tiết'), findsNWidgets(2));

      await t.tap(find.text('Nợ và vay'));
      await t.pumpAndSettle();
      expect(find.text('Đã trả trong kỳ'), findsNothing);
    });

    testWidgets('are left out when there is nothing, or it failed to load', (
      t,
    ) async {
      await _open(t, cases: StubReportCases(noHoldings: true));
      expect(find.text('Nợ và vay'), findsNothing);
      expect(find.text('Lãi/lỗ trong tháng'), findsNothing);
      expect(find.text('Cơ cấu'), findsOneWidget);
      await _open(t, cases: StubReportCases(holdingsFail: true));
      expect(find.text('Nợ và vay'), findsNothing);
      expect(find.text('Lãi/lỗ trong tháng'), findsNothing);
      expect(find.text('Tổng thu nhập'), findsOneWidget);
    });
  });

  group('budget', () {
    testWidgets('one line for the running month', (t) async {
      await _open(t, budget: MonthBudget(limit: 15000000, spent: 9320000));
      expect(find.text('Đã dùng 62% ngân sách'), findsOneWidget);
      expect(find.text('Còn 5.680.000 ₫'), findsOneWidget);
      expect(find.text('Đặt ngân sách tháng'), findsNothing);
    });

    testWidgets('a finished month over its budget says by how much', (t) async {
      await _open(
        t,
        cases: StubReportCases(finished: true),
        budget: MonthBudget(limit: 9000000, spent: 9320000),
        on: '2026-09-12',
      );
      expect(find.text('Tháng 9, 2026'), findsOneWidget);
      expect(find.text('Đã dùng 104% ngân sách'), findsOneWidget);
      expect(find.text('Vượt 320.000 ₫'), findsOneWidget);
    });

    testWidgets('only the running month offers to set one', (t) async {
      await _open(t);
      expect(find.text('Đặt ngân sách tháng'), findsOneWidget);
      await _open(t, cases: StubReportCases(finished: true), on: '2026-09-12');
      expect(find.text('Tháng 9, 2026'), findsOneWidget);
      expect(find.text('Đặt ngân sách tháng'), findsNothing);
    });
  });

  testWidgets('a finished month is compared with the whole month before', (
    t,
  ) async {
    await _open(t, cases: StubReportCases(finished: true), on: '2026-09-12');
    expect(find.text('So với tháng 8'), findsOneWidget);
    expect(find.text('so tháng 8'), findsNWidgets(4));
    expect(find.text('so cùng kỳ'), findsNothing);
  });

  group('breakdown', () {
    testWidgets('is titled Cơ cấu and offers the whole list per tab', (
      t,
    ) async {
      await _open(t);
      expect(find.text('Cơ cấu'), findsOneWidget);
      expect(find.text('Xem cả 9 danh mục'), findsOneWidget);
      await t.tap(find.text('Thu').last);
      await t.pumpAndSettle();
      // One income category: everything is on the card already.
      expect(find.text('Lương'), findsOneWidget);
      expect(find.textContaining('Xem cả'), findsNothing);
      await t.tap(find.text('Ví'));
      await t.pumpAndSettle();
      expect(find.text('Vietcombank'), findsOneWidget);
      expect(find.textContaining('Xem cả'), findsNothing);
    });

    testWidgets('the button opens every category with its share', (t) async {
      _tall(t, size: const Size(390, 2600));
      // Registers the stubbed model; the router below supplies both routes.
      await f1App(const SizedBox());
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (context, state) => const ReportPage()),
          GoRoute(
            path: '/reports/breakdown',
            builder: (context, state) =>
                ReportBreakdownPage(args: state.extra! as BreakdownPageArgs),
          ),
        ],
      );
      await t.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('vi'),
          localizationsDelegates: S.localizationsDelegates,
          supportedLocales: S.supportedLocales,
          routerConfig: router,
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Xem cả 9 danh mục'));
      await t.pumpAndSettle();
      expect(find.text('Cơ cấu chi tiêu'), findsOneWidget);
      expect(find.text('Tổng chi tiêu'), findsOneWidget);
      expect(find.textContaining('9.320.000'), findsOneWidget);
      expect(find.text('9 DANH MỤC'), findsOneWidget);
      expect(find.text('Chi nhiều nhất trước'), findsNothing);
      // Every parent is listed: Ăn uống (two children folded), then the rest.
      for (final name in [
        'Ăn uống',
        'Nhà ở',
        'Đi lại',
        'Mua sắm',
        'Sức khoẻ',
        'Giải trí',
        'Giáo dục',
        'Quà tặng',
        'Linh tinh',
      ]) {
        expect(find.text(name), findsOneWidget, reason: name);
      }
      expect(find.text('Khác'), findsNothing);
      expect(t.takeException(), isNull);
    });
  });

  testWidgets('every card fits a narrow, large-text screen', (t) async {
    for (final scale in [1.3, 2.0]) {
      await _open(
        t,
        budget: MonthBudget(limit: 15000000, spent: 9320000),
        scale: scale,
        size: const Size(320, 640),
      );
      expect(t.takeException(), isNull, reason: 'x$scale');
      for (var i = 0; i < 8; i++) {
        await t.drag(find.byType(ListView).first, const Offset(0, -700));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: 'x$scale scroll $i');
      }
    }
  });
}
