import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../onboarding/domain/onboarding_answers.dart';
import '../../domain/overview_order.dart';

/// Four quick actions, and a chip under them that opens a second row; closed
/// by default, kept open on this phone once opened. [purposes] decide which
/// ones are on top ([quickActionOrder]).
/// Always usable, even while the overview is loading or failed.
class QuickActions extends StatefulWidget {
  const QuickActions({
    required this.expanded,
    required this.onExpandedChanged,
    this.purposes = const [],
    super.key,
  });

  final Iterable<OnboardingGoal> purposes;
  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;

  @override
  State<QuickActions> createState() => _QuickActionsState();
}

class _QuickActionsState extends State<QuickActions> {
  static const _perRow = 4;

  late bool expanded = widget.expanded;

  void _toggle() {
    setState(() => expanded = !expanded);
    widget.onExpandedChanged(expanded);
  }

  _Action _action(BuildContext context, QuickAction action) {
    final s = S.of(context);
    final c = context.colors;
    final (icon, color, label, path) = switch (action) {
      QuickAction.income => (
        LucideIcons.arrowDownToLine,
        c.roleMoney,
        s.homeQuickIncome,
        '/record?type=income',
      ),
      QuickAction.transfer => (
        LucideIcons.arrowRightLeft,
        c.roleMoney,
        s.homeQuickTransfer,
        '/record?type=transfer',
      ),
      QuickAction.wallets => (
        LucideIcons.walletMinimal,
        c.roleMoney,
        s.homeQuickWallets,
        '/wallets',
      ),
      QuickAction.investments => (
        LucideIcons.trendingUp,
        c.roleInvest,
        s.homeQuickInvestments,
        '/me/investments',
      ),
      QuickAction.debts => (
        LucideIcons.handCoins,
        c.roleMoney,
        s.meDebts,
        '/me/debts',
      ),
      QuickAction.goals => (
        LucideIcons.target,
        c.rolePlan,
        s.meGoals,
        '/me/goals',
      ),
      QuickAction.budget => (
        LucideIcons.chartPie,
        c.rolePlan,
        s.meBudgetShort,
        '/budgets',
      ),
      QuickAction.netWorth => (
        LucideIcons.chartLine,
        c.roleMoney,
        s.meNetWorth,
        '/me/net-worth',
      ),
    };
    return _Action(
      icon: icon,
      color: color,
      label: label,
      onTap: () => context.push(path),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final actions = [
      for (final action in quickActionOrder(widget.purposes))
        _action(context, action),
    ];
    Widget row(Iterable<_Action> actions) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, action) in actions.indexed) ...[
          if (i > 0) const SizedBox(width: FreevaSpace.s2),
          action,
        ],
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row(actions.take(_perRow)),
        if (expanded) ...[
          const SizedBox(height: FreevaSpace.s4),
          row(actions.skip(_perRow)),
        ],
        // At the end, clear of the "+" in the middle of the tab bar.
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Semantics(
            button: true,
            expanded: expanded,
            label: expanded ? s.homeQuickLess : s.homeQuickMore,
            onTap: _toggle,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _toggle,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  FreevaSpace.s5,
                  FreevaSpace.s2,
                  0,
                  0,
                ),
                child: Container(
                  width: 44,
                  height: 28,
                  decoration: BoxDecoration(
                    color: c.bgSubtle,
                    borderRadius: BorderRadius.circular(FreevaRadius.full),
                  ),
                  child: Icon(
                    expanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                    size: 16,
                    color: c.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        onTap: onTap,
        excludeSemantics: true,
        child: PressScale(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: c.bgSurface,
                    borderRadius: BorderRadius.circular(FreevaRadius.lg),
                    boxShadow: FreevaElevation.action,
                  ),
                  child: Icon(icon, size: 24, color: color),
                ),
                const SizedBox(height: FreevaSpace.s2),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: FreevaTypography.label.copyWith(
                    height: 1.2,
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
