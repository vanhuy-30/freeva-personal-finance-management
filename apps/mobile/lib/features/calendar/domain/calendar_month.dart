class CalendarMonth {
  const CalendarMonth({
    required this.month,
    required this.timezone,
    required this.today,
    required this.days,
  });

  final String month;
  final String timezone;
  final String today;
  final List<CalendarDay> days;

  CalendarDay? dayOn(String date) {
    for (final day in days) {
      if (day.date == date) return day;
    }
    return null;
  }

  /// Days with something still to pay or to post, [except] left out, showing
  /// only that part.
  List<CalendarDay> upcoming({String? except}) => [
    for (final day in days)
      if (day.date != except)
        if (day.waiting case final left when left.count > 0) left,
  ];
}

class CalendarDay {
  const CalendarDay({
    required this.date,
    required this.transactions,
    required this.recurring,
    required this.bills,
  });

  final String date;
  final List<CalendarTransactionItem> transactions;
  final List<CalendarRecurringItem> recurring;
  final List<CalendarBillItem> bills;

  CalendarDay get waiting => CalendarDay(
    date: date,
    transactions: const [],
    recurring: recurring,
    bills: [
      for (final bill in bills)
        if (!bill.paid) bill,
    ],
  );

  int get count => transactions.length + recurring.length + bills.length;
  bool get hasTransactions => transactions.isNotEmpty;
  bool get hasRecurring => recurring.isNotEmpty;
  bool get hasBills => bills.isNotEmpty;
}

class CalendarTransactionItem {
  const CalendarTransactionItem({
    required this.id,
    required this.type,
    required this.amountMinor,
    required this.currencyCode,
    required this.categoryName,
    this.name,
    this.categoryId,
  });

  final String id;
  final String type;
  final BigInt amountMinor;
  final String currencyCode;
  final String? categoryName;

  /// Store, or the name given to the rule. Null from an older server.
  final String? name;
  final String? categoryId;
}

class CalendarRecurringItem {
  const CalendarRecurringItem({
    required this.id,
    required this.type,
    required this.amountMinor,
    required this.currencyCode,
    required this.categoryName,
    this.name,
    this.categoryId,
    required this.occurredOn,
  });

  final String id;
  final String type;
  final BigInt amountMinor;
  final String currencyCode;
  final String? categoryName;

  /// Store, or the name given to the rule. Null from an older server.
  final String? name;
  final String? categoryId;
  final String occurredOn;
}

class CalendarBillItem {
  const CalendarBillItem({
    required this.id,
    required this.name,
    required this.dueOn,
    required this.amountMinor,
    required this.amountKind,
    required this.currencyCode,
    required this.paid,
    required this.overdue,
    this.categoryId,
  });

  final String id;
  final String name;
  final String dueOn;
  final BigInt amountMinor;
  final String amountKind;
  final String currencyCode;
  final bool paid;
  final bool overdue;
  final String? categoryId;
}
