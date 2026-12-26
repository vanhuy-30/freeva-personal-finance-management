enum WalletType { cash, bank, ewallet, credit }

class WalletCurrency {
  const WalletCurrency(this.code, this.minorDigits);
  final String code;
  final int minorDigits;
}

class WalletDraft {
  const WalletDraft({
    required this.name,
    required this.type,
    required this.currency,
    required this.initialBalance,
    this.creditLimit,
    this.closeDay,
    this.dueDay,
    this.minimumPayment,
    this.statementDue,
  });
  final String name;
  final WalletType type;
  final String currency;
  final BigInt initialBalance;
  final BigInt? creditLimit;
  final int? closeDay;
  final int? dueDay;
  final BigInt? minimumPayment;

  /// Card: closed statements still unpaid when the card was added; part of
  /// the starting debt.
  final BigInt? statementDue;
}

/// A card's last closed statement, worked out by the server from the close
/// and due days.
class CardStatement {
  const CardStatement({
    required this.dueOn,
    required this.nextDueOn,
    required this.remaining,
  });

  final DateTime dueOn;

  /// Due day of the statement still open.
  final DateTime nextDueOn;

  /// Still to pay of the closed statement.
  final BigInt remaining;
}

class Wallet {
  const Wallet({
    required this.id,
    required this.createdAt,
    required this.draft,
    required this.balance,
    required this.version,
    required this.sortOrder,
    required this.archived,
    this.hasTransactions = false,
    this.openedOn,
    this.statementRemaining,
    this.statement,
  });
  final String id;
  final DateTime createdAt;
  final WalletDraft draft;
  final BigInt balance;
  final int version;
  final int sortOrder;
  final bool archived;

  /// Any transaction, deleted ones included: type and currency are locked.
  final bool hasTransactions;

  /// yyyy-MM-dd: the balance counts transactions from this day on; earlier
  /// ones are history only. Null from older servers (everything counts).
  final String? openedOn;

  /// Card: what is left of [WalletDraft.statementDue] after the payments made
  /// into the card since it was opened; null without one.
  final BigInt? statementRemaining;

  /// Card with both a close and a due day; null otherwise and from older
  /// servers.
  final CardStatement? statement;
}
