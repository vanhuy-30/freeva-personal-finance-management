import 'wallet.dart';
import '../../server_config/domain/app_limits.dart';

enum CreditLevel { normal, high, critical }

/// A credit wallet read as a card: debt, limit and next due date.
class CreditCardStatus {
  const CreditCardStatus({
    required this.wallet,
    required this.used,
    required this.limit,
    required this.nextDue,
  });

  /// Used = debt (the negative part of the balance). [nextDue] is the closed
  /// statement's due day while something of it is left (it may have passed),
  /// then the next statement's; without a statement, the next [dueDay].
  factory CreditCardStatus.of(Wallet wallet, DateTime today) {
    final statement = wallet.statement;
    return CreditCardStatus(
      wallet: wallet,
      used: wallet.balance < BigInt.zero ? -wallet.balance : BigInt.zero,
      limit: wallet.draft.creditLimit,
      nextDue: statement == null
          ? nextDueDate(wallet.draft.dueDay, today)
          : statement.remaining > BigInt.zero
          ? statement.dueOn
          : statement.nextDueOn,
    );
  }

  final Wallet wallet;
  final BigInt used;
  final BigInt? limit;
  final DateTime? nextDue;

  /// What is left of the limit, never below zero; null without a limit.
  BigInt? get available {
    final cap = limit;
    if (cap == null) return null;
    final left = cap - used;
    return left < BigInt.zero ? BigInt.zero : left;
  }

  /// 0–1 of the limit; 0 when there is no limit.
  double get ratio {
    final cap = limit;
    if (cap == null || cap <= BigInt.zero) return 0;
    final value = used * BigInt.from(10000) ~/ cap;
    return (value.toInt() / 10000).clamp(0, 1).toDouble();
  }

  /// Below `creditCard.highUsagePercent` normal, from it high, above
  /// `creditCard.criticalUsagePercent` critical (server config, MOB-P5-001).
  CreditLevel levelWith(AppLimits limits) {
    final percent = ratio * 100;
    if (percent > limits.creditCriticalUsagePercent) {
      return CreditLevel.critical;
    }
    if (percent >= limits.creditHighUsagePercent) {
      return CreditLevel.high;
    }
    return CreditLevel.normal;
  }

  /// Calendar days from [today] to the next due date; null without one.
  int? daysUntilDue(DateTime today) {
    final due = nextDue;
    if (due == null) return null;
    final from = DateTime.utc(today.year, today.month, today.day);
    return DateTime.utc(due.year, due.month, due.day).difference(from).inDays;
  }

  /// The closed statement is settled; false for a card nothing was ever
  /// recorded on.
  bool get paid =>
      wallet.statement?.remaining == BigInt.zero &&
      (used > BigInt.zero || wallet.hasTransactions);

  /// Only a closed statement can be late; a bare due day moves on by itself.
  bool overdue(DateTime today) =>
      wallet.statement != null && (daysUntilDue(today) ?? 0) < 0;

  /// Something to pay that falls due in [days] days or fewer.
  bool dueWithin(DateTime today, int days) {
    final left = daysUntilDue(today);
    return used > BigInt.zero && left != null && left >= 0 && left <= days;
  }
}

/// What is left of the closed statement entered with [wallet], when that is
/// all the card owes on [due]. Null without a statement, or once another one
/// may be due as well: the app does not know how much a later statement holds.
BigInt? closedStatementDue(Wallet wallet, DateTime due) {
  final statement = wallet.statement;
  if (statement != null) return statement.remaining;
  final remaining = wallet.statementRemaining;
  final opened = DateTime.tryParse(wallet.openedOn ?? '');
  if (remaining == null || opened == null) return null;
  // The statement closed on or before the day the card was added.
  final nextClose = nextDueDate(
    wallet.draft.closeDay,
    DateTime(opened.year, opened.month, opened.day + 1),
  );
  final onlyOne = nextClose == null
      ? nextDueDate(wallet.draft.dueDay, opened) == due
      : !nextClose.isBefore(due);
  return onlyOne ? remaining : null;
}

/// Next occurrence of [dueDay] on or after [today]; clamps to month end.
DateTime? nextDueDate(int? dueDay, DateTime today) {
  if (dueDay == null || dueDay < 1) return null;
  DateTime on(int year, int month) {
    final last = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, dueDay > last ? last : dueDay);
  }

  final day = DateTime(today.year, today.month, today.day);
  final thisMonth = on(today.year, today.month);
  return thisMonth.isBefore(day) ? on(today.year, today.month + 1) : thisMonth;
}
