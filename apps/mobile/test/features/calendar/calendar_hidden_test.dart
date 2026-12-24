import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/widgets/balances_hidden_scope.dart';
import 'package:mobile/features/calendar/domain/calendar_month.dart';
import 'package:mobile/features/calendar/presentation/pages/calendar_page.dart';
import 'package:mobile/features/calendar/presentation/viewmodels/calendar_view_model.dart';

import '../recurring/recurring_stub.dart';
import 'calendar_fakes.dart';

CalendarMonth _october() => CalendarMonth(
  month: '2026-10',
  timezone: 'Asia/Ho_Chi_Minh',
  today: '2026-10-21',
  days: [
    CalendarDay(
      date: '2026-10-20',
      transactions: [
        CalendarTransactionItem(
          id: '1',
          type: 'expense',
          amountMinor: BigInt.from(-65000),
          currencyCode: 'VND',
          categoryName: 'Ăn uống',
        ),
        CalendarTransactionItem(
          id: '2',
          type: 'income',
          amountMinor: BigInt.from(18500000),
          currencyCode: 'VND',
          categoryName: 'Lương',
        ),
      ],
      recurring: const [],
      bills: const [],
    ),
  ],
);

void main() {
  tearDown(() => getIt.reset());

  testWidgets('hidden balances: the day keeps spending, hides income', (
    t,
  ) async {
    final h = (await t.runAsync(
      () => recurringApp(
        const BalancesHiddenScope(hidden: true, child: CalendarPage()),
      ),
    ))!;
    getIt.registerSingleton<CalendarViewModel>(FakeCalendar(_october()));
    await t.pumpWidget(h.app);
    h.router.push('/page');
    await t.pumpAndSettle();
    await t.tap(find.text('20'));
    await t.pumpAndSettle();
    expect(find.textContaining('65.000'), findsOneWidget);
    expect(find.text('Lương'), findsOneWidget);
    expect(find.textContaining('18.500.000'), findsNothing);
  });
}
