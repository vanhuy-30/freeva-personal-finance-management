import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/balances_hidden_scope.dart';
import 'package:mobile/features/budgets/domain/budget.dart';
import 'package:mobile/features/home/presentation/widgets/month_tile.dart';
import 'package:mobile/features/home/presentation/widgets/overview_states.dart';

import 'fixtures.dart';
import 'home_fakes.dart';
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

  testWidgets('not enough money: the same figure as Chi tiêu tháng', (
    tester,
  ) async {
    final base = pa3Overview();
    final model = StubHomeViewModel(
      data: overview(
        flow: base.month,
        budget: base.budget,
        pace: paceOf(
          label: PaceLabel.short,
          shortfall: 1200000,
          expected: ExpectedShortfall(
            on: DateTime(2026, 11, 30),
            amountMinor: BigInt.from(7800000),
            duesMinor: BigInt.from(3200000),
            incomeMinor: BigInt.zero,
            dailyMinor: BigInt.from(6600000),
            days: 20,
          ),
        ),
        loadedAt: DateTime(2026, 11, 10, 9),
      ),
    );
    await tester.pumpWidget(await homeApp(model));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Thiếu tiền'), findsOneWidget);
    expect(find.text('Sẽ thiếu khoảng 7.800.000'), findsOneWidget);
    expect(find.textContaining('1.200.000'), findsNothing);
  });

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
    expect(find.text('Khoảng 480.000/ngày'), findsOneWidget);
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
    expect(find.text('−65.000'), findsOneWidget);
  });

  testWidgets('B2 hides the month tile amounts, percentages stay', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, 'hidden');
    final handle = tester.ensureSemantics();
    // Spent, left and per day.
    for (final secret in ['5.400.000', '9.600.000', '480.000']) {
      expect(
        find.textContaining(secret, findRichText: true),
        findsNothing,
        reason: secret,
      );
      expect(
        find.bySemanticsLabel(RegExp(RegExp.escape(secret))),
        findsNothing,
        reason: secret,
      );
    }
    expect(find.bySemanticsLabel('Đã chi tháng 11 ••••••'), findsOneWidget);
    handle.dispose();
    expect(find.text('Còn lại ••••••'), findsOneWidget);
    expect(find.text('Khoảng ••••••/ngày'), findsOneWidget);
    expect(find.text('36%'), findsOneWidget);
    expect(find.text('Dự báo cả tháng 86%'), findsOneWidget);
  });

  group('month tile with hidden balances', () {
    Future<void> pumpTile(
      WidgetTester tester, {
      required int spent,
      BudgetSummary? budget,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('vi'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: BalancesHiddenScope(
          hidden: true,
          child: Scaffold(
            body: MonthTile(
              monthLabel: '11',
              spentMinor: BigInt.from(spent),
              currency: 'VND',
              digits: 0,
              today: DateTime(2026, 11, 10),
              periodFrom: DateTime(2026, 11, 1),
              periodTo: DateTime(2026, 11, 30),
              budget: budget,
            ),
          ),
        ),
      ),
    );

    final amount = RegExp(r'\d{1,3}(\.\d{3})+');

    void expectNoAmount(WidgetTester tester) {
      final handle = tester.ensureSemantics();
      expect(find.textContaining(amount, findRichText: true), findsNothing);
      expect(find.bySemanticsLabel(amount), findsNothing);
      handle.dispose();
    }

    testWidgets('over budget', (tester) async {
      await pumpTile(tester, spent: 0, budget: budgetOf(15000000, 15600000));
      expectNoAmount(tester);
      expect(find.text('Vượt ••••••'), findsOneWidget);
      expect(find.text('104%'), findsOneWidget);
    });

    testWidgets('no budget', (tester) async {
      await pumpTile(tester, spent: 5400000);
      expectNoAmount(tester);
      expect(
        find.bySemanticsLabel(RegExp('Chi tháng 11 ••••••')),
        findsOneWidget,
      );
    });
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

  void phone(WidgetTester tester, {double height = 1000}) {
    tester.view.physicalSize = Size(390, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('MOB-P6-017 first run: the real Overview, with the next step in '
      'place of an empty balance', (tester) async {
    phone(tester);
    await pump(tester, 'firstRun');
    expect(find.text('Chào Minh'), findsOneWidget);
    expect(find.text('Đã xong 1/5'), findsOneWidget);
    expect(find.text('Thêm ví để xem số dư'), findsOneWidget);
    expect(find.text('Thêm ví'), findsOneWidget);
    expect(find.text('Tài sản ròng'), findsNothing);
    expect(find.text('Ghi khoản chi đầu tiên'), findsNothing);
    expect(find.byTooltip('Tìm giao dịch'), findsOneWidget);
    expect(find.text('Ghi thu'), findsOneWidget);
    expect(find.text('Còn lại 10.000.000'), findsOneWidget);
    expect(find.text('Gần đây'), findsOneWidget);
    expect(find.text('Giao dịch sẽ hiện ở đây'), findsOneWidget);
    expect(find.text('Xem giao dịch'), findsNothing);
  });

  testWidgets('MOB-P6-017 picked purposes put their shortcut in the top row', (
    tester,
  ) async {
    phone(tester);
    await pump(tester, 'firstRun');
    expect(find.text('Ngân sách'), findsOneWidget);
    expect(find.text('Vay và nợ'), findsOneWidget);
    expect(find.text('Đầu tư'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Xem thêm'));
    await tester.pump();
    expect(find.text('Đầu tư'), findsOneWidget);
    expect(find.text('Ví của tôi'), findsOneWidget);
  });

  testWidgets('with wallets the net worth card is back, the next step sits '
      'under it', (tester) async {
    phone(tester, height: 1200);
    await pump(tester, 'firstRunWallets');
    expect(find.text('Đã xong 2/5'), findsOneWidget);
    expect(find.text('Ghi ngay'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Tài sản ròng')).dy,
      lessThan(tester.getTopLeft(find.text('Ghi khoản chi đầu tiên')).dy),
    );
  });

  testWidgets('✕ without a wallet brings the usual balance card back', (
    tester,
  ) async {
    phone(tester);
    final model = homeState('firstRun');
    await tester.pumpWidget(await homeApp(model));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Ẩn thẻ này'));
    await tester.pump();
    expect(model.checklistHidden, isTrue);
    expect(find.text('Thêm ví để xem số dư'), findsNothing);
    expect(find.text('Tài sản ròng'), findsOneWidget);
  });

  testWidgets('only the PIN left: "Để sau" finishes the card', (tester) async {
    phone(tester, height: 1600);
    final model = homeState('pin');
    await tester.pumpWidget(await homeApp(model));
    await tester.pump();
    expect(find.text('Đã xong 2/3'), findsOneWidget);
    expect(find.text('Đặt PIN'), findsOneWidget);
    await tester.tap(find.text('Để sau'));
    await tester.pump();
    expect(model.pinStepSkipped, isTrue);
    expect(find.text('Khoá app bằng PIN'), findsNothing);
  });

  testWidgets('"Xem tất cả": passing a step ticks it, the card follows', (
    tester,
  ) async {
    phone(tester);
    final model = homeState('firstRun');
    await tester.pumpWidget(await homeApp(model));
    await tester.pump();
    await tester.tap(find.text('Xem tất cả'));
    await tester.pumpAndSettle();
    expect(find.text('Bắt đầu nào'), findsOneWidget);
    expect(find.text('1/5'), findsOneWidget);
    expect(find.text('Đặt ngân sách tháng'), findsOneWidget);
    await tester.tap(find.text('Không có'));
    await tester.pumpAndSettle();
    expect(model.checklistSkipped, {'debt'});
    expect(find.text('2/5'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Đã xong 2/5'), findsOneWidget);
  });

  testWidgets('"Xem tất cả": VoiceOver reads an open step as tappable', (
    tester,
  ) async {
    phone(tester);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(await homeApp(homeState('firstRun')));
    await tester.pump();
    await tester.tap(find.text('Xem tất cả'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Ghi khoản nợ đang có').last),
      isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('"Xem tất cả" closes when the last step is passed', (
    tester,
  ) async {
    phone(tester, height: 1600);
    await tester.pumpWidget(await homeApp(homeState('pin')));
    await tester.pump();
    await tester.tap(find.text('Xem tất cả'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Để sau').last);
    await tester.pumpAndSettle();
    expect(find.text('Bắt đầu nào'), findsNothing);
    expect(find.text('Ghi thu'), findsOneWidget);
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
    'firstRunWallets',
    'pin',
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
