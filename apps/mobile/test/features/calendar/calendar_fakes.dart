import 'package:flutter/foundation.dart';
import 'package:mobile/features/calendar/domain/calendar_month.dart';
import 'package:mobile/features/calendar/presentation/viewmodels/calendar_view_model.dart';

class FakeCalendar extends ChangeNotifier implements CalendarViewModel {
  FakeCalendar(this.month);

  int loads = 0;

  @override
  CalendarMonth? month;
  @override
  late String selectedMonth = month!.month;
  @override
  bool loading = false;
  @override
  bool loaded = true;
  @override
  Future<void> load([String? value]) async => loads++;
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// November 2026 over the rules of `recurring_stub.dart`; today is the 3rd.
CalendarMonth novemberMonth() => CalendarMonth(
  month: '2026-11',
  timezone: 'Asia/Ho_Chi_Minh',
  today: '2026-11-03',
  days: [
    CalendarDay(
      date: '2026-11-01',
      transactions: const [],
      recurring: const [],
      bills: [_bill('net', 'Internet', '2026-11-01', 250000, paid: true)],
    ),
    CalendarDay(
      date: '2026-11-03',
      transactions: [
        CalendarTransactionItem(
          id: 'pho',
          type: 'expense',
          amountMinor: BigInt.from(-65000),
          currencyCode: 'VND',
          name: 'Phở Thìn',
          categoryName: 'Ăn uống',
        ),
      ],
      recurring: const [],
      bills: const [],
    ),
    CalendarDay(
      date: '2026-11-05',
      transactions: const [],
      recurring: [
        CalendarRecurringItem(
          id: 'salary',
          type: 'income',
          amountMinor: BigInt.from(18500000),
          currencyCode: 'VND',
          name: 'Lương',
          categoryName: null,
          occurredOn: '2026-11-05',
        ),
      ],
      bills: [
        _bill('power', 'Tiền điện', '2026-11-05', 850000, estimated: true),
      ],
    ),
    CalendarDay(
      date: '2026-11-15',
      transactions: const [],
      recurring: const [],
      bills: [_bill('school', 'Học phí', '2026-11-15', 6230000)],
    ),
  ],
);

CalendarBillItem _bill(
  String id,
  String name,
  String due,
  int amount, {
  bool paid = false,
  bool estimated = false,
}) => CalendarBillItem(
  id: id,
  name: name,
  dueOn: due,
  amountMinor: BigInt.from(amount),
  amountKind: estimated ? 'estimated' : 'fixed',
  currencyCode: 'VND',
  categoryId: id,
  paid: paid,
  overdue: false,
);
