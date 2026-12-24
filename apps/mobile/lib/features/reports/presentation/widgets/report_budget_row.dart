import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/money_display.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../budgets/domain/budget.dart';
import '../../../budgets/domain/budget_use_cases.dart';
import '../../../budgets/presentation/widgets/budget_limit_row.dart';
import '../../domain/report.dart';

/// Board MgReport: one line saying how much of the month's budget is used. The
/// month in progress opens Chi tiêu tháng, or offers to set a budget when there
/// is none. Brings its own space above, so nothing is left when it is hidden.
class ReportBudgetRow extends StatefulWidget {
  const ReportBudgetRow({
    required this.period,
    required this.running,
    required this.currency,
    required this.minorDigits,
    this.revision,
    super.key,
  });

  final ReportPeriod period;

  /// The month in progress; a finished one is only read.
  final bool running;
  final String currency;
  final int minorDigits;

  /// The report this card sits under. A new one (the report reloaded after a
  /// save) reloads the budget too, so both show the same spending.
  final Object? revision;

  @override
  State<ReportBudgetRow> createState() => _ReportBudgetRowState();
}

class _ReportBudgetRowState extends State<ReportBudgetRow> {
  BudgetSummary? _budget;
  Pace? _pace;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ReportBudgetRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final samePeriod =
        oldWidget.period.from == widget.period.from &&
        oldWidget.period.to == widget.period.to;
    if (!samePeriod) {
      _load();
    } else if (!identical(oldWidget.revision, widget.revision)) {
      // Same month refreshed: keep the card on screen, swap the numbers.
      _load(quiet: true);
    }
  }

  Future<void> _load({bool quiet = false}) async {
    if (!quiet) {
      setState(() {
        _loading = true;
        _failed = false;
      });
    }
    final result = await getIt<BudgetUseCases>().current(
      on: widget.period.from,
    );
    if (!mounted) return;
    result.fold(
      (_) => setState(() {
        _loading = false;
        _failed = true;
        _budget = null;
      }),
      (current) => setState(() {
        _loading = false;
        _budget = current.budget;
        _pace = current.pace;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    if (_loading) {
      return const Padding(
        padding: _top,
        child: SkeletonBox(height: 66, radius: 24),
      );
    }
    final budget = _budget;
    if (budget != null && budget.currencyCode == widget.currency) {
      return Padding(padding: _top, child: _line(context, budget));
    }
    if (_failed || !widget.running) return const SizedBox.shrink();
    final budgetsPath =
        '/budgets?on=${Uri.encodeQueryComponent(widget.period.from)}';
    return Padding(
      padding: _top,
      child: FreevaCard(
        list: true,
        onTap: () => context.push(budgetsPath),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.tintBlue,
                borderRadius: BorderRadius.circular(FreevaRadius.sm),
              ),
              child: ExcludeSemantics(
                child: Icon(
                  LucideIcons.plus,
                  size: FreevaSize.iconInline,
                  color: c.tintBlueFg,
                ),
              ),
            ),
            const SizedBox(width: FreevaSpace.s3),
            Expanded(
              child: Text(
                s.reportBudgetSet,
                style: FreevaTypography.titleM.copyWith(color: c.textPrimary),
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 16, color: c.textSecondary),
          ],
        ),
      ),
    );
  }

  static const _top = EdgeInsets.only(top: FreevaSpace.s4);

  Widget _line(BuildContext context, BudgetSummary budget) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final pace = _pace?.currencyCode == budget.currencyCode ? _pace : null;
    final left = pace?.remainingMinor ?? budget.remainingMinor;
    final bps = pace?.usedBps ?? budget.percentBps;
    final over = left.isNegative;
    final amount =
        '${formatMoneyText(left.abs(), widget.minorDigits, locale)} '
        '${MoneyDisplay.symbolFor(budget.currencyCode)}';
    return FreevaCard(
      onTap: widget.running ? () => context.push('/spending') : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // At large text the amount drops to its own line.
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: FreevaSpace.s2,
                  children: [
                    Text(
                      s.reportBudgetUsed('${(bps / 100).round()}'),
                      style: FreevaTypography.bodyM.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      over
                          ? s.reportBudgetOver(amount)
                          : s.reportBudgetLeft(amount),
                      style: FreevaTypography.bodyS.copyWith(
                        fontWeight: over ? FontWeight.w600 : FontWeight.w400,
                        color: over ? c.statusDanger : c.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.running) ...[
                const SizedBox(width: FreevaSpace.s2),
                Icon(
                  LucideIcons.chevronRight,
                  size: FreevaSize.iconXs,
                  color: c.textSecondary,
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          FreevaProgressBar(value: bps / 10000, color: budgetUseColor(c, bps)),
        ],
      ),
    );
  }
}
