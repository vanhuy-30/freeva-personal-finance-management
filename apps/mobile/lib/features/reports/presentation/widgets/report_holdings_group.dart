import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/widgets/balances_hidden_scope.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/money/signed_money.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/group_more_row.dart';
import '../../../../core/widgets/money_display.dart';
import '../../domain/report_holdings.dart';
import 'change_line.dart';

/// "Nợ và vay" and "Đầu tư" (board MgReport): how each moved in the viewed
/// period, one closed row each. Opening one shows what the change is made of
/// and the way to its own screen. Investments show gain or loss, not the value
/// change: what was put in or taken out is left out.
class ReportHoldingsGroup extends StatelessWidget {
  const ReportHoldingsGroup({
    required this.debt,
    required this.due,
    required this.invest,
    required this.periodLabel,
    required this.monthly,
    required this.currency,
    required this.digits,
    super.key,
  });

  final DebtChange? debt;
  final LoanDue? due;
  final InvestChange? invest;

  /// "Trong tháng 11".
  final String periodLabel;

  /// The viewed period is a month.
  final bool monthly;
  final String currency;
  final int digits;

  @override
  Widget build(BuildContext context) => FreevaCard(
    list: true,
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        if (debt case final change?) _debt(context, change),
        if (debt != null && invest != null)
          Divider(height: 1, color: context.colors.borderDivider),
        if (invest case final change?) _invest(context, change),
      ],
    ),
  );

  Widget _debt(BuildContext context, DebtChange change) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    String money(BigInt v) =>
        maskMoney(context, formatMoneyText(v, digits, locale));
    final delta = change.change;
    final flat = delta == BigInt.zero;
    final next = due;
    return _Row(
      title: s.reportDebtTitle,
      label: s.reportDebtChange,
      value: maskMoney(context, signedMoney(delta, digits, locale)),
      // Debt going down is good news: green. Going up is not.
      tone: flat
          ? c.textPrimary
          : delta.isNegative
          ? c.statusSuccess
          : c.statusDanger,
      periodLabel: periodLabel,
      pill: flat
          ? null
          : (delta.isNegative ? s.reportDebtFalling : s.reportDebtRising),
      stats: [
        (s.reportDebtPaid, money(change.paid)),
        (
          s.reportDebtBorrowed,
          money(change.borrowed.isNegative ? BigInt.zero : change.borrowed),
        ),
      ],
      footnote: next == null
          ? null
          : next.amount == null
          ? s.reportDebtDueNoAmount(_day(s, next.dueOn, locale))
          : s.reportDebtDue(
              '${money(next.amount!)} ${MoneyDisplay.symbolFor(currency)}',
              _day(s, next.dueOn, locale),
            ),
      onOpen: () => context.push('/me/debts'),
    );
  }

  Widget _invest(BuildContext context, InvestChange change) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    String money(BigInt v) =>
        maskMoney(context, formatMoneyText(v, digits, locale));
    final loss = change.pnl.isNegative;
    final flat = change.pnl == BigInt.zero;
    final bps = change.pnlBps;
    return _Row(
      title: s.reportInvestTitle,
      label: monthly ? s.reportInvestPnlMonth : s.reportInvestPnl,
      value: maskMoney(context, signedMoney(change.pnl, digits, locale)),
      tone: flat
          ? c.textPrimary
          : loss
          ? c.statusDanger
          : c.moneyIncome,
      periodLabel: periodLabel,
      pill: bps == null || flat
          ? null
          : '${loss ? '▼' : '▲'} ${percentText(bps, locale)}',
      stats: [
        (s.reportInvestAdded, money(change.invested)),
        (s.reportInvestWithdrawn, money(change.withdrawn)),
      ],
      onOpen: () => context.push('/me/investments'),
    );
  }
}

String _day(S s, String day, String locale) =>
    DateFormat(s.reportShortDatePattern, locale).format(DateTime.parse(day));

class _Row extends StatefulWidget {
  const _Row({
    required this.title,
    required this.label,
    required this.value,
    required this.tone,
    required this.periodLabel,
    required this.pill,
    required this.stats,
    required this.onOpen,
    this.footnote,
  });

  final String title;
  final String label;
  final String value;
  final Color tone;
  final String periodLabel;
  final String? pill;
  final List<(String, String)> stats;
  final VoidCallback onOpen;
  final String? footnote;

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final small = FreevaTypography.label.copyWith(
      fontWeight: FontWeight.w400,
      color: c.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          container: true,
          expanded: _open,
          child: InkWell(
            onTap: () => setState(() => _open = !_open),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: FreevaSpace.s4,
                  vertical: FreevaSpace.s2,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: FreevaTypography.titleM.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                          Text(widget.label, style: small),
                        ],
                      ),
                    ),
                    const SizedBox(width: FreevaSpace.s3),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          widget.value,
                          maxLines: 1,
                          style: FreevaTypography.titleM.copyWith(
                            color: widget.tone,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: FreevaSpace.s3),
                    Icon(
                      _open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                      size: FreevaSize.iconSm,
                      color: c.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_open) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              FreevaSpace.s4,
              FreevaSpace.s1,
              FreevaSpace.s4,
              FreevaSpace.s3,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(widget.periodLabel, style: small)),
                    if (widget.pill case final pill?)
                      _Pill(text: pill, tone: widget.tone),
                  ],
                ),
                const SizedBox(height: FreevaSpace.s2),
                _Stats(widget.stats),
                if (widget.footnote case final note?) ...[
                  const SizedBox(height: FreevaSpace.s2),
                  _Footnote(note),
                ],
              ],
            ),
          ),
          GroupMoreRow(label: s.reportDetail, onTap: widget.onOpen),
        ],
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.tone});

  final String text;
  final Color tone;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: tone.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(FreevaRadius.full),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Text(
        text,
        style: FreevaTypography.label.copyWith(
          fontWeight: FontWeight.w600,
          color: tone,
        ),
      ),
    ),
  );
}

/// Two tiles side by side; one under the other on a narrow screen or with
/// large text.
class _Stats extends StatelessWidget {
  const _Stats(this.stats);

  final List<(String, String)> stats;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final tiles = [for (final (label, value) in stats) _Stat(label, value)];
      if (box.maxWidth / scale < 300) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, tile) in tiles.indexed) ...[
              if (i > 0) const SizedBox(height: FreevaSpace.s2),
              tile,
            ],
          ],
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, tile) in tiles.indexed) ...[
              if (i > 0) const SizedBox(width: FreevaSpace.s2),
              Expanded(child: tile),
            ],
          ],
        ),
      );
    },
  );
}

class _Footnote extends StatelessWidget {
  const _Footnote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.statusWarningBg,
        borderRadius: BorderRadius.circular(FreevaRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Text(
          text,
          style: FreevaTypography.bodyS.copyWith(
            fontWeight: FontWeight.w500,
            color: c.statusWarning,
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.bgSubtle,
        borderRadius: BorderRadius.circular(FreevaRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: FreevaTypography.label.copyWith(
              fontWeight: FontWeight.w400,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            style: FreevaTypography.titleM.copyWith(
              color: c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
