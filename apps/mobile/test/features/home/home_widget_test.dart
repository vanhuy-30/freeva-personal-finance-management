import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/features/home/presentation/widgets/overview_states.dart';

import 'home_test_app.dart';

void main() {
  tearDown(() => getIt.reset());

  Future<void> pump(
    WidgetTester tester,
    String state, {
    double scale = 1,
  }) async {
    await tester.pumpWidget(
      await homeApp(homeState(state), scale: scale, goals: homeGoals(state)),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('PA 3 shows net worth, quick actions, tiles and recent', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, 'ready');
    expect(find.text('Chào Minh'), findsOneWidget);
    expect(find.text('Tài sản ròng'), findsOneWidget);
    expect(find.textContaining('703.609.734'), findsOneWidget);
    expect(find.text('1,8% tháng này'), findsOneWidget);
    expect(find.text('966.009.734'), findsOneWidget);
    expect(find.text('262.400.000'), findsOneWidget);
    expect(find.text('Đầu tư chiếm 92%'), findsOneWidget);
    expect(find.text('Bằng 27% tài sản'), findsOneWidget);
    expect(find.text('Ghi thu'), findsOneWidget);
    expect(find.text('Đã chi tháng 11'), findsOneWidget);
    expect(
      find.textContaining('5.400.000', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Còn lại 9.600.000'), findsOneWidget);
    expect(find.text('Đúng nhịp'), findsOneWidget);
    expect(find.text('Nên chi dưới 480.000/ngày'), findsOneWidget);
    expect(find.text('Dự báo cả tháng 86%'), findsOneWidget);
    expect(find.text('31.030.000'), findsOneWidget);
    expect(find.text('3 khoản đến 30/11'), findsOneWidget);
    expect(find.text('Học phí còn 5 ngày'), findsOneWidget);
    expect(find.text('Thẻ chính · hạn 25/11'), findsOneWidget);
    expect(find.text('Mua nhà'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    // Current value, ▲ with the percent, and the gain against cost.
    expect(find.text('893.479.734'), findsOneWidget);
    expect(find.text('▲ 8,0%'), findsOneWidget);
    expect(find.text('+63.229.734'), findsOneWidget);
    expect(find.text('Phở Thìn'), findsOneWidget);
    expect(find.text('−65.000'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'trừ 65.000 đồng, Phở Thìn, Ăn uống · Tiền mặt · 21/10',
      ),
      findsOneWidget,
    );
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Ghi thu'), greaterThan(top('Bằng 27% tài sản')));
    expect(top('Đã chi tháng 11'), greaterThan(top('Ghi thu')));
    expect(top('Sắp phải trả'), greaterThan(top('Đã chi tháng 11')));
    expect(top('Sắp phải trả'), top('Thẻ tín dụng'));
  });

  testWidgets('Có and Nợ show what they are made of, with the currency', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, 'ready');
    await tester.tap(find.text('Có'));
    await tester.pumpAndSettle();
    expect(find.text('Có gồm'), findsOneWidget);
    expect(find.text('Ví'), findsWidgets);
    expect(find.text('Tiền cho mượn'), findsNothing);
    expect(find.text('Tổng'), findsOneWidget);
    expect(find.textContaining('72.530.000 ₫'), findsOneWidget);
    expect(find.textContaining('893.479.734 ₫'), findsOneWidget);
    expect(find.textContaining('966.009.734 ₫'), findsWidgets);
    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nợ'));
    await tester.pumpAndSettle();
    expect(find.text('Nợ gồm'), findsOneWidget);
    expect(find.text('Thẻ tín dụng'), findsWidgets);
    expect(find.text('Khoản vay'), findsWidgets);
    expect(find.textContaining('250.000.000 ₫'), findsOneWidget);
    expect(find.textContaining('262.400.000 ₫'), findsWidgets);
  });

  testWidgets('B2 hides balances only', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, 'hidden');
    expect(find.textContaining('703.609.734'), findsNothing);
    expect(find.text('966.009.734'), findsNothing);
    expect(find.text('262.400.000'), findsNothing);
    final handle = tester.ensureSemantics();
    // Upcoming, investments and the salary row, on top of the card's figures.
    for (final secret in ['31.030.000', '893.479.734', '18.500.000']) {
      expect(find.textContaining(secret), findsNothing, reason: secret);
      expect(
        find.bySemanticsLabel(RegExp(RegExp.escape(secret))),
        findsNothing,
        reason: secret,
      );
    }
    handle.dispose();
    expect(find.text('Còn lại 9.600.000'), findsOneWidget);
    expect(find.text('−65.000'), findsOneWidget);
  });

  testWidgets('B3 keeps other currencies apart', (tester) async {
    await pump(tester, 'multi');
    expect(find.text('Tài sản ròng'), findsOneWidget);
    expect(find.text('1.250,00'), findsOneWidget);
    expect(find.text('USD · 1 ví'), findsOneWidget);
    expect(find.bySemanticsLabel('1.250,00 USD · 1 ví'), findsOneWidget);
  });

  testWidgets('B4 the card tile shows the most used card', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, 'debt');
    expect(find.text('Thẻ tín dụng'), findsWidgets);
    expect(find.text('Thẻ chính · hạn 25/10'), findsOneWidget);
    expect(find.text('17.400.000'), findsOneWidget);
    expect(find.textContaining('78%', findRichText: true), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Thẻ tín dụng')).dy,
      greaterThan(tester.getTopLeft(find.text('Đã chi tháng 10')).dy),
    );
  });

  testWidgets('B5 new month: no budget yet and last month review', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, 'newMonth');
    expect(find.text('Chi tháng 11'), findsOneWidget);
    expect(find.text('Xem theo danh mục'), findsOneWidget);
    expect(find.text('Xem lại tháng 10'), findsOneWidget);
    expect(find.textContaining('01/11'), findsOneWidget);
    expect(find.text('Bắt đầu nào'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Chi tháng 11')).dy,
      lessThan(tester.getTopLeft(find.text('Xem lại tháng 10')).dy),
    );
  });

  testWidgets('first run: greeting, compact balance, checklist, hint', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, 'firstRun');
    expect(find.text('Chào Minh'), findsOneWidget);
    expect(find.text('Tổng số dư'), findsOneWidget);
    expect(find.text('Bắt đầu nào'), findsOneWidget);
    expect(find.text('0/5'), findsOneWidget);
    expect(find.text('Thêm các ví của bạn'), findsOneWidget);
    expect(find.text('Ghi khoản nợ đang có'), findsOneWidget);
    expect(find.text('Thêm tài sản đang có'), findsOneWidget);
    expect(find.text('Không có'), findsNWidgets(2));
    expect(find.text('Thêm ví'), findsOneWidget);
    expect(find.text('Ghi ngay'), findsNothing);
    expect(find.text('Khoá app bằng PIN'), findsOneWidget);
    expect(find.text('Giao dịch sẽ hiện ở đây'), findsOneWidget);
    expect(find.text('Ghi thu'), findsNothing);
    expect(find.byTooltip('Tìm giao dịch'), findsNothing);
    expect(find.byTooltip('Ẩn số dư'), findsOneWidget);
    expect(find.text('Thu tháng 10'), findsNothing);
  });

  testWidgets('first run: "Để sau" and "Không có" tick their steps, ✕ hides '
      'the card', (tester) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final model = homeState('firstRun');
    await tester.pumpWidget(await homeApp(model));
    await tester.pump();
    await tester.tap(find.text('Để sau'));
    await tester.pump();
    expect(find.text('1/5'), findsOneWidget);
    await tester.tap(find.text('Không có').first);
    await tester.pump();
    expect(model.checklistSkipped, {'debt'});
    expect(find.text('2/5'), findsOneWidget);
    expect(find.text('Để sau'), findsNothing);
    expect(find.text('Khoá app bằng PIN'), findsOneWidget);
    await tester.tap(find.byTooltip('Ẩn thẻ Bắt đầu nào'));
    await tester.pump();
    expect(find.text('Bắt đầu nào'), findsNothing);
    expect(find.text('Ghi thu'), findsOneWidget);
  });

  testWidgets('only the PIN left: full Overview with the card', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final model = homeState('ready')..hasPin = false;
    await tester.pumpWidget(await homeApp(model));
    await tester.pump();
    expect(find.text('Bắt đầu nào'), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('Ghi thu'), findsOneWidget);
    expect(find.text('Giao dịch sẽ hiện ở đây'), findsNothing);
  });

  testWidgets('B6 loading keeps greeting and quick actions, no fake zero', (
    tester,
  ) async {
    await pump(tester, 'loading');
    expect(find.text('Chào Minh'), findsOneWidget);
    expect(find.text('Ghi thu'), findsOneWidget);
    expect(find.byType(BalanceSkeleton), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('B7 offline keeps data with the time', (tester) async {
    await pump(tester, 'offline');
    expect(find.text('Đang ngoại tuyến'), findsOneWidget);
    expect(find.text('Số liệu lúc 09:30. Vẫn ghi chi được.'), findsOneWidget);
    expect(find.text('Highlands'), findsOneWidget);
    expect(find.text('Chờ đồng bộ'), findsOneWidget);
    expect(find.textContaining('48.250.000'), findsWidgets);
  });

  testWidgets('B8 error card retries', (tester) async {
    final model = homeState('error');
    await tester.pumpWidget(await homeApp(model));
    await tester.pump();
    expect(find.text('Chưa tải được số dư'), findsOneWidget);
    expect(find.text('Dữ liệu của bạn vẫn an toàn.'), findsOneWidget);
    final before = model.loads;
    await tester.tap(find.text('Thử lại'));
    expect(model.loads, before + 1);
    expect(find.text('Ghi thu'), findsOneWidget);
  });

  testWidgets('first load with no network: calm offline card, can still log', (
    tester,
  ) async {
    final model = homeState('error')
      ..loadFailedOffline = true
      ..pending = [highlands(), highlands()];
    await tester.pumpWidget(await homeApp(model));
    await tester.pump();
    expect(find.text('Không có mạng'), findsOneWidget);
    expect(
      find.text('Bạn vẫn có thể ghi giao dịch. Freeva sẽ gửi lại khi có mạng.'),
      findsOneWidget,
    );
    expect(find.text('2 thay đổi đang chờ gửi'), findsOneWidget);
    expect(find.text('Chưa tải được số dư'), findsNothing);
    final before = model.loads;
    await tester.tap(find.text('Thử lại'));
    expect(model.loads, before + 1);
    expect(find.text('Ghi thu'), findsOneWidget);
  });

  testWidgets('offline card shows no count when nothing waits', (tester) async {
    final model = homeState('error')..loadFailedOffline = true;
    await tester.pumpWidget(await homeApp(model));
    await tester.pump();
    expect(find.text('Không có mạng'), findsOneWidget);
    expect(find.textContaining('đang chờ gửi'), findsNothing);
  });

  testWidgets('the eye toggles hiding', (tester) async {
    await pump(tester, 'ready');
    await tester.tap(find.byTooltip('Ẩn số dư'));
    await tester.pump();
    expect(find.textContaining('703.609.734'), findsNothing);
  });

  for (final state in [
    'ready',
    'multi',
    'debt',
    'newMonth',
    'loading',
    'offline',
    'error',
    'firstRun',
  ]) {
    testWidgets('$state fits 320 pt at 1.3× text', (tester) async {
      tester.view.physicalSize = const Size(320, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pump(tester, state, scale: 1.3);
      expect(tester.takeException(), isNull);
    });
  }
}
