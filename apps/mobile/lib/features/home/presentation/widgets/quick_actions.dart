import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/press_scale.dart';

/// Four quick actions: Ghi thu · Chuyển tiền · Ví của tôi · Đầu tư. The
/// chip under them opens a second row (Vay và nợ · Mục tiêu · Ngân sách ·
/// Tài sản ròng); closed by default, kept open on this phone once opened.
/// Always usable, even while the overview is loading or failed.
class QuickActions extends StatefulWidget {
  const QuickActions({
    required this.expanded,
    required this.onExpandedChanged,
    super.key,
  });

  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;

  @override
  State<QuickActions> createState() => _QuickActionsState();
}

class _QuickActionsState extends State<QuickActions> {
  late bool expanded = widget.expanded;

  void _toggle() {
    setState(() => expanded = !expanded);
    widget.onExpandedChanged(expanded);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    Widget row(List<_Action> actions) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(width: FreevaSpace.s2),
          actions[i],
        ],
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row([
          _Action(
            icon: LucideIcons.arrowDownToLine,
            color: c.roleMoney,
            label: s.homeQuickIncome,
            onTap: () => context.push('/record?type=income'),
          ),
          _Action(
            icon: LucideIcons.arrowRightLeft,
            color: c.roleMoney,
            label: s.homeQuickTransfer,
            onTap: () => context.push('/record?type=transfer'),
          ),
          _Action(
            icon: LucideIcons.walletMinimal,
            color: c.roleMoney,
            label: s.homeQuickWallets,
            onTap: () => context.push('/wallets'),
          ),
          _Action(
            icon: LucideIcons.trendingUp,
            color: c.roleInvest,
            label: s.homeQuickInvestments,
            onTap: () => context.push('/me/investments'),
          ),
        ]),
        if (expanded) ...[
          const SizedBox(height: FreevaSpace.s4),
          row([
            _Action(
              icon: LucideIcons.handCoins,
              color: c.roleMoney,
              label: s.meDebts,
              onTap: () => context.push('/me/debts'),
            ),
            _Action(
              icon: LucideIcons.target,
              color: c.rolePlan,
              label: s.meGoals,
              onTap: () => context.push('/me/goals'),
            ),
            _Action(
              icon: LucideIcons.chartPie,
              color: c.rolePlan,
              label: s.meBudgetShort,
              onTap: () => context.push('/budgets'),
            ),
            _Action(
              icon: LucideIcons.chartLine,
              color: c.roleMoney,
              label: s.meNetWorth,
              onTap: () => context.push('/me/net-worth'),
            ),
          ]),
        ],
        Center(
          child: Semantics(
            button: true,
            expanded: expanded,
            label: expanded ? s.homeQuickLess : s.homeQuickMore,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _toggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  FreevaSpace.s5,
                  FreevaSpace.s2,
                  FreevaSpace.s5,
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
