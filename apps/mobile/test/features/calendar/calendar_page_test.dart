import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/features/calendar/domain/calendar_month.dart';
import 'package:mobile/features/calendar/presentation/pages/calendar_page.dart';
import 'package:mobile/features/calendar/presentation/viewmodels/calendar_view_model.dart';

import '../recurring/recurring_stub.dart';
import 'calendar_fakes.dart';

void main() {
  tearDown(() => getIt.reset());

  Future<(RecurringHarness, FakeCalendar)> open(
    WidgetTester t, {
    CalendarMonth? month,
  }) async {
    t.view.physicalSize = const Size(390, 1100);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final h = (await t.runAsync(() => recurringApp(const CalendarPage())))!;
    final calendar = FakeCalendar(month ?? novemberMonth());
    getIt.registerSingleton<CalendarViewModel>(calendar);
    await h.model.load();
    await t.pumpWidget(h.app);
    h.router.push('/page');
    await t.pumpAndSettle();
    return (h, calendar);
  }

  testWidgets('MOB-P6-022 today opens with what is still to come below it', (
    t,
  ) async {
    await open(t);
    expect(find.text('Hôm nay · 03/11'.toUpperCase()), findsOneWidget);
    expect(find.text('Phở Thìn'), findsOneWidget);
    expect(find.text('SẮP TỚI TRONG THÁNG'), findsOneWidget);
    expect(find.text('Tiền điện'), findsOneWidget);
    expect(find.text('Còn 2 ngày'), findsOneWidget);
    expect(find.text('Lương'), findsOneWidget);
    // "Mở" told nobody whether the bill was paid.
    expect(find.textContaining('Mở'), findsNothing);
  });

  testWidgets('MOB-P6-022 a bill opens its rule', (t) async {
    final (h, _) = await open(t);
    await t.tap(find.text('Tiền điện'));
    await t.pumpAndSettle();
    expect(
      h.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/me/recurring/power',
    );
  });

  testWidgets('MOB-P6-022 a waiting bill is paid from the calendar', (t) async {
    final (h, calendar) = await open(t);
    await t.tap(find.text('Ghi đã trả').first);
    await t.pumpAndSettle();
    expect(find.text('Đã trả Tiền điện?'), findsOneWidget);
    final loads = calendar.loads;
    await t.tap(find.text('Xác nhận đã trả'));
    await t.pumpAndSettle();
    expect(h.cases.confirms, hasLength(1));
    expect(calendar.loads, greaterThan(loads));
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('MOB-P6-022 picking a day shows that day only once', (t) async {
    await open(t);
    await t.tap(find.text('5'));
    await t.pumpAndSettle();
    expect(find.textContaining('05/11'.toUpperCase()), findsWidgets);
    expect(find.text('Tiền điện'), findsOneWidget);
    expect(find.text('Phở Thìn'), findsNothing);
    await t.tap(find.text('9'));
    await t.pumpAndSettle();
    expect(find.text('Không có khoản nào'), findsOneWidget);
  });

  testWidgets('MOB-P6-022 a paid bill says so and has nothing to record', (
    t,
  ) async {
    await open(t);
    await t.tap(find.text('1').first);
    await t.pumpAndSettle();
    expect(find.text('Internet'), findsOneWidget);
    expect(find.text('Đã trả'), findsOneWidget);
  });

  testWidgets('MOB-P6-022 a month without anything keeps the grid', (t) async {
    await open(
      t,
      month: const CalendarMonth(
        month: '2026-11',
        timezone: 'Asia/Ho_Chi_Minh',
        today: '2026-11-03',
        days: [],
      ),
    );
    expect(find.text('30'), findsOneWidget);
    expect(find.text('Không còn khoản nào sắp tới.'), findsOneWidget);
  });

  testWidgets('MOB-P6-022 a transfer without a name says so once', (t) async {
    await open(
      t,
      month: CalendarMonth(
        month: '2026-11',
        timezone: 'Asia/Ho_Chi_Minh',
        today: '2026-11-03',
        days: [
          CalendarDay(
            date: '2026-11-03',
            transactions: [
              CalendarTransactionItem(
                id: 'move',
                categoryName: null,
                type: 'transfer',
                amountMinor: BigInt.from(300000),
                currencyCode: 'VND',
              ),
            ],
            recurring: const [],
            bills: const [],
          ),
        ],
      ),
    );
    expect(find.text('Chuyển ví'), findsOneWidget);
  });
}
