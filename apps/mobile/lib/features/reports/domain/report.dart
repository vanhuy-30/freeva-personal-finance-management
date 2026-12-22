import '../../wallets/domain/wallet.dart';

enum ReportPeriodKind { week, month, year, range }

class ReportPeriodQuery {
  const ReportPeriodQuery.week({this.on})
    : kind = ReportPeriodKind.week,
      from = null,
      to = null;
  const ReportPeriodQuery.month({this.on})
    : kind = ReportPeriodKind.month,
      from = null,
      to = null;
  const ReportPeriodQuery.year({this.on})
    : kind = ReportPeriodKind.year,
      from = null,
      to = null;
  const ReportPeriodQuery.range(this.from, this.to)
    : kind = ReportPeriodKind.range,
      on = null;

  final ReportPeriodKind kind;
  final String? on;
  final String? from;
  final String? to;
}

class ReportPeriod {
  const ReportPeriod({
    required this.kind,
    required this.from,
    required this.to,
    required this.timezone,
    required this.fiscalMonthStartDay,
  });

  final ReportPeriodKind kind;
  final String from;
  final String to;
  final String timezone;
  final int fiscalMonthStartDay;
}

class CashflowTotal {
  const CashflowTotal({
    required this.currency,
    required this.incomeMinor,
    required this.expenseMinor,
    required this.netMinor,
  });

  final String currency;
  final BigInt incomeMinor;
  final BigInt expenseMinor;
  final BigInt netMinor;
}

class CashflowCategoryRow {
  const CashflowCategoryRow({
    required this.categoryId,
    required this.parentId,
    required this.currency,
    required this.incomeMinor,
    required this.expenseMinor,
    this.transactionCount = 0,
    this.name,
    this.parentName,
  });

  final String? categoryId;
  final String? parentId;
  final String currency;
  final BigInt incomeMinor;
  final BigInt expenseMinor;

  /// Income and expense transactions behind this row.
  final int transactionCount;
  final String? name;
  final String? parentName;

  CashflowCategoryRow withNames(String? name, String? parentName) =>
      CashflowCategoryRow(
        categoryId: categoryId,
        parentId: parentId,
        currency: currency,
        incomeMinor: incomeMinor,
        expenseMinor: expenseMinor,
        transactionCount: transactionCount,
        name: name,
        parentName: parentName,
      );
}

class CashflowAccountRow {
  const CashflowAccountRow({
    required this.accountId,
    required this.currency,
    required this.incomeMinor,
    required this.expenseMinor,
    required this.transferMinor,
    required this.netMinor,
    this.name,
    this.type,
  });

  final String accountId;
  final String currency;
  final BigInt incomeMinor;
  final BigInt expenseMinor;
  final BigInt transferMinor;
  final BigInt netMinor;
  final String? name;
  final WalletType? type;

  CashflowAccountRow withName(String name, WalletType type) =>
      CashflowAccountRow(
        accountId: accountId,
        currency: currency,
        incomeMinor: incomeMinor,
        expenseMinor: expenseMinor,
        transferMinor: transferMinor,
        netMinor: netMinor,
        name: name,
        type: type,
      );
}

/// Why a currency is left out of display totals (BE-P2-013).
enum UnconvertedReason { missingRate, fractional }

class UnconvertedCurrency {
  const UnconvertedCurrency({required this.currency, required this.reason});

  final String currency;
  final UnconvertedReason reason;
}

/// Display-only cashflow in one currency. Currencies that did not convert
/// exactly are in [unconverted] and add nothing to the numbers.
class CashflowConverted {
  const CashflowConverted({
    required this.currency,
    required this.incomeMinor,
    required this.expenseMinor,
    required this.unconverted,
  });

  final String currency;
  final BigInt incomeMinor;
  final BigInt expenseMinor;
  final List<UnconvertedCurrency> unconverted;
}

/// Money in the non-credit wallets of one currency at the end of the period
/// and at the end of the one before it.
class WalletBalance {
  const WalletBalance({
    required this.currency,
    required this.endMinor,
    required this.previousEndMinor,
  });

  final String currency;
  final BigInt endMinor;
  final BigInt previousEndMinor;
}

class CashflowReport {
  const CashflowReport({
    required this.period,
    required this.totals,
    required this.byCategory,
    required this.byAccount,
    this.converted,
    this.walletBalances = const [],
  });

  final ReportPeriod period;
  final List<CashflowTotal> totals;
  final List<CashflowCategoryRow> byCategory;
  final List<CashflowAccountRow> byAccount;

  /// Only when the request named a display currency.
  final CashflowConverted? converted;

  /// Wallet money at the end of this period and of the previous one.
  final List<WalletBalance> walletBalances;

  CashflowReport withRows(
    List<CashflowCategoryRow> categories,
    List<CashflowAccountRow> accounts,
  ) => CashflowReport(
    period: period,
    totals: totals,
    byCategory: categories,
    byAccount: accounts,
    converted: converted,
    walletBalances: walletBalances,
  );
}

/// What "Có" and "Nợ" are made of. Assets are positive, debts negative; the
/// first three add up to "Có", the last three to "Nợ".
class NetWorthParts {
  const NetWorthParts({
    required this.walletsMinor,
    required this.lentMinor,
    required this.investmentsMinor,
    required this.cardsMinor,
    required this.loansMinor,
    required this.borrowedMinor,
  });

  final BigInt walletsMinor;
  final BigInt lentMinor;
  final BigInt investmentsMinor;
  final BigInt cardsMinor;
  final BigInt loansMinor;
  final BigInt borrowedMinor;
}

class NetWorthTotal {
  const NetWorthTotal({
    required this.currency,
    required this.assetsMinor,
    required this.liabilitiesMinor,
    required this.netWorthMinor,
    this.parts,
  });

  final String currency;
  final BigInt assetsMinor;
  final BigInt liabilitiesMinor;
  final BigInt netWorthMinor;

  /// Null from older servers.
  final NetWorthParts? parts;
}

/// Display-only totals in one currency; see [CashflowConverted].
class NetWorthConverted {
  const NetWorthConverted({
    required this.currency,
    required this.assetsMinor,
    required this.liabilitiesMinor,
    required this.netWorthMinor,
    required this.unconverted,
    this.parts,
  });

  final String currency;
  final BigInt assetsMinor;
  final BigInt liabilitiesMinor;
  final BigInt netWorthMinor;
  final List<UnconvertedCurrency> unconverted;

  /// Null from older servers or when a part did not convert exactly.
  final NetWorthParts? parts;
}

class NetWorthReport {
  const NetWorthReport({required this.items, this.converted});

  final List<NetWorthTotal> items;
  final NetWorthConverted? converted;
}

class NamedCashflow {
  const NamedCashflow({required this.report, required this.currencies});

  final CashflowReport report;
  final List<WalletCurrency> currencies;

  int digitsOf(String currency) =>
      currencies
          .where((item) => item.code == currency)
          .map((item) => item.minorDigits)
          .firstOrNull ??
      0;
}

class TrendTotal {
  const TrendTotal({
    required this.currency,
    required this.incomeMinor,
    required this.expenseMinor,
  });

  final String currency;
  final BigInt incomeMinor;
  final BigInt expenseMinor;
}

/// One bar of the trend chart: an inclusive period and its totals per currency.
class TrendBucket {
  const TrendBucket({
    required this.from,
    required this.to,
    required this.totals,
  });

  final String from;
  final String to;
  final List<TrendTotal> totals;

  /// Expense magnitude in [currency]; zero when the bucket has none.
  BigInt expenseOf(String currency) =>
      totals
          .where((total) => total.currency == currency)
          .map((total) => total.expenseMinor.abs())
          .firstOrNull ??
      BigInt.zero;
}

/// Oldest-first buckets; the last one is the period being viewed.
class TrendReport {
  const TrendReport({required this.kind, required this.buckets});

  final ReportPeriodKind kind;
  final List<TrendBucket> buckets;
}

/// One leaf expense category in a month review (server-ranked top 3).
class MonthReviewCategory {
  const MonthReviewCategory({
    required this.categoryId,
    required this.parentId,
    required this.expenseMinor,
    required this.transactionCount,
    this.name,
    this.parentName,
  });

  final String? categoryId;
  final String? parentId;
  final BigInt expenseMinor;
  final int transactionCount;
  final String? name;
  final String? parentName;

  MonthReviewCategory withNames(String? name, String? parentName) =>
      MonthReviewCategory(
        categoryId: categoryId,
        parentId: parentId,
        expenseMinor: expenseMinor,
        transactionCount: transactionCount,
        name: name,
        parentName: parentName,
      );
}

/// Totals and top categories for one currency in the month review.
class MonthReviewCurrency {
  const MonthReviewCurrency({
    required this.currency,
    required this.incomeMinor,
    required this.expenseMinor,
    required this.savingsMinor,
    required this.savingsRateBps,
    required this.topCategories,
  });

  final String currency;
  final BigInt incomeMinor;
  final BigInt expenseMinor;
  final BigInt savingsMinor;
  final int? savingsRateBps;
  final List<MonthReviewCategory> topCategories;

  MonthReviewCurrency withCategories(List<MonthReviewCategory> categories) =>
      MonthReviewCurrency(
        currency: currency,
        incomeMinor: incomeMinor,
        expenseMinor: expenseMinor,
        savingsMinor: savingsMinor,
        savingsRateBps: savingsRateBps,
        topCategories: categories,
      );
}

/// Server projection of one fiscal month: totals + top expense leaves.
class MonthReviewReport {
  const MonthReviewReport({required this.period, required this.currencies});

  final ReportPeriod period;
  final List<MonthReviewCurrency> currencies;

  MonthReviewReport withCurrencies(List<MonthReviewCurrency> currencies) =>
      MonthReviewReport(period: period, currencies: currencies);
}

class NamedMonthReview {
  const NamedMonthReview({required this.report, required this.currencies});

  final MonthReviewReport report;
  final List<WalletCurrency> currencies;

  int digitsOf(String currency) =>
      currencies
          .where((item) => item.code == currency)
          .map((item) => item.minorDigits)
          .firstOrNull ??
      0;
}
