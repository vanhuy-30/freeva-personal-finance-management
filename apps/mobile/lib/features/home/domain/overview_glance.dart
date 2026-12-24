import '../../investments/domain/investment.dart';
import '../../net_worth/domain/net_worth_history.dart';

/// How far net worth moved this month; [bps] only where a percent means
/// something.
typedef NetWorthChange = ({BigInt minor, int? bps});

/// Above this a percent only says "a lot".
const _maxChangeBps = 99900;

/// Net worth change since the end of the day before [monthFrom]. The percent
/// is of that day's value and left out when either end is not above zero or it
/// runs past 999%. Null without such a day, when it was zero (a new account),
/// or when nothing worth a line changed.
NetWorthChange? netWorthChange(NetWorthSeries? series, String monthFrom) {
  final points = series?.points ?? const <NetWorthPoint>[];
  if (points.length < 2) return null;
  NetWorthPoint? base;
  for (final point in points) {
    if (point.asOf.compareTo(monthFrom) < 0) base = point;
  }
  if (base == null || base.netWorthMinor == BigInt.zero) return null;
  final now = points.last.netWorthMinor;
  final change = now - base.netWorthMinor;
  if (change == BigInt.zero) return null;
  if (base.netWorthMinor.isNegative || now <= BigInt.zero) {
    return (minor: change, bps: null);
  }
  final bps = (change * BigInt.from(10000) ~/ base.netWorthMinor).toInt();
  // Would read "0,0%".
  if (bps.abs() < 5) return null;
  return (minor: change, bps: bps.abs() > _maxChangeBps ? null : bps);
}

/// "Đầu tư" tile: value, gain and the faint line, in one currency.
class InvestmentGlance {
  const InvestmentGlance({
    required this.valueMinor,
    required this.unrealizedMinor,
    required this.trend,
    required this.costMinor,
    this.kinds = const [],
    this.unrealizedBps,
  });

  final BigInt valueMinor;
  final BigInt unrealizedMinor;

  /// Money put in (vốn).
  final BigInt costMinor;

  /// Categories held, largest first; shown when the tile has the full width.
  final List<InvestmentTotal> kinds;

  /// Null when nothing is priced yet.
  final int? unrealizedBps;

  /// Oldest-first values; fewer than two means no line.
  final List<BigInt> trend;
}

/// Null when the user holds nothing in [currency]. The line comes from the
/// investment part of [series] when it is in the same currency.
InvestmentGlance? investmentGlance(
  InvestmentSummary? summary,
  NetWorthSeries? series,
  String currency,
) {
  final total = summary?.totalOf(currency);
  if (total == null || total.currentValueMinor <= BigInt.zero) return null;
  return InvestmentGlance(
    valueMinor: total.currentValueMinor,
    unrealizedMinor: total.unrealizedMinor,
    unrealizedBps: total.unrealizedBps,
    costMinor: total.costBasisMinor,
    kinds: summary!.kindsOf(currency),
    trend: series == null || series.currency != currency
        ? const []
        : [
            for (final point in series.points)
              if (point.investmentMinor case final BigInt value) value,
          ],
  );
}
