/// The server's one answer on this month's spending pace (MOB-P6-015).
/// Screens only show it; none of them works these numbers out again.
enum PaceLabel { short, over, likelyOver, fast, onTrack }

enum PaceDueKind { bill, recurring, card, loan }

class PaceDue {
  const PaceDue({
    required this.dueOn,
    required this.amountMinor,
    required this.kind,
    required this.name,
    this.ruleId,
    this.cash = true,
  });

  final DateTime dueOn;
  final BigInt amountMinor;
  final PaceDueKind kind;

  /// Empty when the item has no name of its own.
  final String name;
  final String? ruleId;

  /// Leaves a wallet, so it is part of [Pace.upcomingMinor].
  final bool cash;
}

/// An expense left out of the budget.
class PaceExcluded {
  const PaceExcluded({
    required this.name,
    required this.amountMinor,
    required this.date,
    this.ruleId,
    this.categoryId,
  });

  final String name;
  final BigInt amountMinor;
  final DateTime date;

  /// Set while the rule is still due, so it can be edited.
  final String? ruleId;

  /// Root category of an expense already paid.
  final String? categoryId;
}

/// The wallets' worst day this month, day-to-day spending included. The parts
/// run up to [on]: wallet + income − dues − daily = −[amountMinor].
class ExpectedShortfall {
  const ExpectedShortfall({
    required this.on,
    required this.amountMinor,
    required this.duesMinor,
    required this.incomeMinor,
    required this.dailyMinor,
    required this.days,
  });

  final DateTime on;
  final BigInt amountMinor;
  final BigInt duesMinor;
  final BigInt incomeMinor;
  final BigInt dailyMinor;

  /// Days of day-to-day spending counted.
  final int days;
}

class Pace {
  const Pace({
    required this.currencyCode,
    required this.periodTo,
    required this.daysLeft,
    required this.spentMinor,
    required this.forecastMinor,
    required this.dailyRegularMinor,
    required this.upcomingMinor,
    required this.upcomingCountedMinor,
    required this.incomeAheadMinor,
    this.label,
    this.limitMinor,
    this.remainingMinor,
    this.usedBps,
    this.forecastBps,
    this.overPercent,
    this.topCategoryName,
    this.perDayMinor,
    this.shortfallMinor,
    this.expectedShortfall,
    this.walletMinor,
    this.endMinor,
    this.endLowMinor,
    this.endHighMinor,
    this.runsOutOn,
    this.dues = const [],
    this.excluded = const [],
  });

  final String currencyCode;
  final DateTime periodTo;

  /// Null in the first days of the month and without a budget.
  final PaceLabel? label;
  final int daysLeft;
  final BigInt? limitMinor;
  final BigInt spentMinor;
  final BigInt? remainingMinor;
  final int? usedBps;

  /// Spending expected for the whole month.
  final BigInt forecastMinor;
  final int? forecastBps;

  /// Set when the forecast passes the limit.
  final int? overPercent;
  final String? topCategoryName;
  final BigInt dailyRegularMinor;
  final BigInt upcomingMinor;
  final BigInt upcomingCountedMinor;
  final BigInt? perDayMinor;
  final BigInt? shortfallMinor;

  /// Set when the wallet money will not last the month, day-to-day spending
  /// included; null from an older server.
  final ExpectedShortfall? expectedShortfall;
  final BigInt? walletMinor;
  final BigInt incomeAheadMinor;

  /// Wallet money at the end of the month.
  final BigInt? endMinor;
  final BigInt? endLowMinor;
  final BigInt? endHighMinor;
  final DateTime? runsOutOn;
  final List<PaceDue> dues;
  final List<PaceExcluded> excluded;

  /// Dues that leave a wallet, soonest first.
  Iterable<PaceDue> get cashDues => dues.where((due) => due.cash);
}
