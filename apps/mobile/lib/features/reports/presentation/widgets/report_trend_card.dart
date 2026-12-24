import 'package:flutter/material.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../domain/report.dart';
import '../../domain/report_period.dart';
import '../../domain/report_trend.dart';
import '../viewmodels/report_view_model.dart';
import 'trend_bars.dart';
import 'trend_labels.dart';

/// "Xu hướng chi" follows the Tuần · Tháng · Năm filter above it: bars for 8 weeks, 6 months or the years with data, plus
/// their average. Hidden when the trend cannot be loaded; the totals above it
/// do not depend on it.
class ReportTrendCard extends StatelessWidget {
  const ReportTrendCard({
    required this.model,
    required this.currency,
    required this.digits,
    required this.today,
    super.key,
  });

  final ReportViewModel model;
  final String currency;
  final int digits;

  /// Device calendar date: the last bar is still running when it ends later.
  final String today;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final trend = model.trend;
    if (trend == null && model.trendFailed) return const SizedBox.shrink();
    final locale = Localizations.localeOf(context).toString();
    final series = trend == null
        ? null
        : trendSeries(trend, currency, today: today);
    final partial = series == null ? null : _partial(series.bars.last, today);
    // While the period runs, the one before is shown cut to the same days.
    final before = partial == null ? null : model.previous;
    final same = before == null
        ? null
        : (
            label: _sameDaysLabel(s, model.trendKind, before.period),
            expense: before.totals
                .where((row) => row.currency == currency)
                .fold(BigInt.zero, (sum, row) => sum + row.expenseMinor.abs()),
          );
    return FreevaCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // At large text the tag drops to its own line.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: FreevaSpace.s2,
            children: [
              Text(
                s.reportTrendTitle,
                style: FreevaTypography.titleM.copyWith(color: c.textPrimary),
              ),
              if (partial != null)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.tintBlue,
                    borderRadius: BorderRadius.circular(FreevaRadius.full),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      s.reportTrendOngoing,
                      style: FreevaTypography.label.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.tintBlueFg,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (series == null)
            const SkeletonBox(height: 164, radius: 12)
          else ...[
            TrendBars(
              series: series,
              kind: model.trendKind,
              currency: currency,
              digits: digits,
              markLast: partial != null,
            ),
            if (partial != null) ...[
              const SizedBox(height: FreevaSpace.s2),
              Text(
                s.reportTrendPartial(partial.elapsed, partial.total),
                style: FreevaTypography.label.copyWith(
                  fontWeight: FontWeight.w400,
                  color: c.textSecondary,
                ),
              ),
            ],
            if (same != null) ...[
              const SizedBox(height: FreevaSpace.s2),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: same.label),
                    TextSpan(
                      text: formatMoneyText(same.expense, digits, locale),
                      style: TextStyle(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                style: FreevaTypography.bodyS.copyWith(
                  color: c.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
            if (series.average case final average?) ...[
              const SizedBox(height: 14),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text:
                          '${trendAverageLabel(s, model.trendKind, series.averageCount)}: ',
                    ),
                    TextSpan(
                      text: formatMoneyText(average, digits, locale),
                      style: TextStyle(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                style: FreevaTypography.bodyS.copyWith(
                  color: c.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

String _sameDaysLabel(S s, ReportPeriodKind kind, ReportPeriod before) {
  final from = DateTime.parse(before.from);
  final days = periodLength(before) ?? 0;
  return switch (kind) {
    ReportPeriodKind.week => s.reportTrendSameWeek(days),
    ReportPeriodKind.year => s.reportTrendSameYear('${from.year}', days),
    _ => s.reportTrendSameMonth('${from.month}', days),
  };
}

/// How far a bar that is still running has got: days so far and in all, or
/// null when the bar has ended (or has not begun) as of [today].
({int elapsed, int total})? _partial(TrendBar bar, String today) {
  final untilEnd = daysApart(today, bar.to);
  final sinceStart = daysApart(bar.from, today);
  final total = periodDays(bar.from, bar.to);
  if (untilEnd == null || sinceStart == null || total == null) return null;
  if (untilEnd <= 0 || sinceStart < 0) return null;
  return (elapsed: sinceStart + 1, total: total);
}
