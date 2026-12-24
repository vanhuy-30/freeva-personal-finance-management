import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/allocation_bar.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/freeva_segmented.dart';
import '../../../../core/widgets/group_more_row.dart';
import '../../domain/category_detail.dart';
import '../../domain/report.dart';
import '../../domain/report_breakdown.dart';
import 'breakdown_rows.dart';
import 'report_wallet_rows.dart';
import '../../../server_config/domain/app_limits.dart';
import '../../../../core/di/injection.dart';

enum _View { expense, income, wallets }

/// "Cơ cấu" (board MgReport): Chi · Thu as one stacked bar over a list of
/// categories, or Ví with what moved through each wallet. The tab is screen state, not data.
class ReportBreakdownCard extends StatefulWidget {
  const ReportBreakdownCard({
    required this.report,
    required this.currency,
    required this.digits,
    this.previous,
    super.key,
  });

  final CashflowReport report;
  final CashflowReport? previous;
  final String currency;
  final int digits;

  @override
  State<ReportBreakdownCard> createState() => _ReportBreakdownCardState();
}

class _ReportBreakdownCardState extends State<ReportBreakdownCard> {
  _View view = _View.expense;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    return FreevaCard(
      // 6 under a last row that is 44 high; RepWallets: 8.
      padding: EdgeInsets.fromLTRB(18, 18, 18, view == _View.wallets ? 8 : 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.reportBreakdownTitle,
            style: FreevaTypography.titleM.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: FreevaSpace.s3),
          FreevaSegmented<_View>(
            compact: true,
            expand: true,
            selected: view,
            onChanged: (next) => setState(() => view = next),
            segments: [
              FreevaSegment(_View.expense, s.reportViewExpense),
              FreevaSegment(_View.income, s.reportViewIncome),
              FreevaSegment(_View.wallets, s.reportViewWallet),
            ],
          ),
          SizedBox(
            height: view == _View.wallets ? FreevaSpace.s2 : FreevaSpace.s3,
          ),
          if (view == _View.wallets)
            ReportWalletRows(
              rows: [
                for (final row in widget.report.byAccount)
                  if (row.currency == widget.currency) row,
              ]..sort((a, b) => b.netMinor.abs().compareTo(a.netMinor.abs())),
              digits: widget.digits,
            )
          else
            _Categories(
              report: widget.report,
              previous: widget.previous,
              kind: view == _View.expense
                  ? BreakdownKind.expense
                  : BreakdownKind.income,
              currency: widget.currency,
              digits: widget.digits,
            ),
        ],
      ),
    );
  }
}

class _Categories extends StatelessWidget {
  const _Categories({
    required this.report,
    required this.previous,
    required this.kind,
    required this.currency,
    required this.digits,
  });

  final CashflowReport report;
  final CashflowReport? previous;
  final BreakdownKind kind;
  final String currency;
  final int digits;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final slices = reportBreakdown(
      report,
      currency,
      kind,
      top: getIt<AppLimitsSource>().requireLimits.reportTopRows,
    ).slices;
    if (slices.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: FreevaSpace.s4),
        child: Text(
          s.reportEmptyHint,
          textAlign: TextAlign.center,
          style: FreevaTypography.bodyS.copyWith(color: c.textSecondary),
        ),
      );
    }
    final count = slices.fold(0, (sum, slice) => sum + slice.categoryCount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: FreevaSpace.s1),
        AllocationBar(
          semanticsLabel: [
            for (final slice in slices)
              '${sliceName(s, slice, withCount: true)} ${slice.percent}%',
          ].join(', '),
          parts: [
            for (final (i, slice) in slices.indexed)
              AllocationPart(
                slice.percent.toDouble(),
                sliceColor(context, i, slice),
              ),
          ],
        ),
        const SizedBox(height: FreevaSpace.s2),
        BreakdownRows(
          sensitive: kind == BreakdownKind.income,
          slices: slices,
          currency: currency,
          digits: digits,
          showShare: true,
          onOpen: (slice) => context.push(
            '/reports/category',
            extra: CategoryDetailArgs(
              report: report,
              currency: currency,
              digits: digits,
              kind: kind,
              slice: slice,
            ),
          ),
        ),
        if (count > slices.length)
          GroupMoreRow(
            label: s.spendingAllCategories(count),
            onTap: () => context.push(
              '/reports/breakdown',
              extra: BreakdownPageArgs(
                report: report,
                previous: previous,
                currency: currency,
                digits: digits,
                kind: kind,
              ),
            ),
          )
        else
          const SizedBox(height: FreevaSpace.s1),
      ],
    );
  }
}
