import 'report.dart';

/// The bars for one currency and their average, for the trend card.
class TrendSeries {
  const TrendSeries({
    required this.bars,
    required this.average,
    required this.averageCount,
  });

  final List<TrendBar> bars;

  /// Mean expense of the bars from the first one with spending to the last,
  /// rounded to a minor unit. Null until at least two bars count, so a new
  /// account is not averaged over months it did not have (owner, 12/12).
  final BigInt? average;

  /// How many bars [average] covers.
  final int averageCount;

  BigInt get peak =>
      bars.fold(BigInt.zero, (a, b) => a > b.expense ? a : b.expense);
}

class TrendBar {
  const TrendBar({
    required this.from,
    required this.to,
    required this.expense,
    required this.current,
  });

  final String from;
  final String to;
  final BigInt expense;

  /// The last bar is the period being viewed.
  final bool current;
}

/// With [today], a last bar that has not ended is left out of the average.
TrendSeries trendSeries(TrendReport trend, String currency, {String? today}) {
  final last = trend.buckets.length - 1;
  final bars = [
    for (var i = 0; i < trend.buckets.length; i++)
      TrendBar(
        from: trend.buckets[i].from,
        to: trend.buckets[i].to,
        expense: trend.buckets[i].expenseOf(currency),
        current: i == last,
      ),
  ];
  final running =
      today != null && bars.isNotEmpty && bars.last.to.compareTo(today) >= 0;
  final done = running ? bars.sublist(0, last) : bars;
  final first = done.indexWhere((bar) => bar.expense > BigInt.zero);
  final counted = first < 0 ? const <TrendBar>[] : done.sublist(first);
  final sum = counted.fold(BigInt.zero, (a, b) => a + b.expense);
  final count = BigInt.from(counted.length);
  return TrendSeries(
    bars: bars,
    average: counted.length < 2
        ? null
        : (sum * BigInt.two + count) ~/ (count * BigInt.two),
    averageCount: counted.length,
  );
}
