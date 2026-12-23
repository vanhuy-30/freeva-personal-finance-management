import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_card.dart';

/// One tile of [ManageGrid].
class ManageCell {
  const ManageCell({
    required this.icon,
    required this.title,
    required this.tint,
    required this.route,
  });
  final IconData icon;
  final String title;
  final (Color, Color) tint;
  final String route;
}

/// The money tiles of "Quản lý tài chính" (board `MeHome`): two rows of four
/// that open
/// the money screens. What you have and owe, then what you plan.
class ManageGrid extends StatelessWidget {
  const ManageGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final assets = [
      ManageCell(
        icon: LucideIcons.walletMinimal,
        title: s.meWallets,
        tint: (c.roleMoneyBg, c.roleMoney),
        route: '/wallets',
      ),
      ManageCell(
        icon: LucideIcons.chartLine,
        title: s.meNetWorth,
        tint: (c.roleMoneyBg, c.roleMoney),
        route: '/me/net-worth',
      ),
      ManageCell(
        icon: LucideIcons.trendingUp,
        title: s.meInvestments,
        tint: (c.roleInvestBg, c.roleInvest),
        route: '/me/investments',
      ),
      ManageCell(
        icon: LucideIcons.handHelping,
        title: s.meDebts,
        tint: (c.roleMoneyBg, c.roleMoney),
        route: '/me/debts',
      ),
    ];
    final plans = [
      ManageCell(
        icon: LucideIcons.chartPie,
        title: s.meBudgetShort,
        tint: (c.rolePlanBg, c.rolePlan),
        route: '/budgets',
      ),
      ManageCell(
        icon: LucideIcons.target,
        title: s.meGoals,
        tint: (c.rolePlanBg, c.rolePlan),
        route: '/me/goals',
      ),
      ManageCell(
        icon: LucideIcons.refreshCw,
        title: s.meRecurring,
        tint: (c.rolePlanBg, c.rolePlan),
        route: '/me/recurring',
      ),
      ManageCell(
        icon: LucideIcons.calendarDays,
        title: s.meCalendarShort,
        tint: (c.rolePlanBg, c.rolePlan),
        route: '/me/calendar',
      ),
    ];
    return _Grid(cells: [...assets, ...plans]);
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.cells});
  final List<ManageCell> cells;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Four across when each name fits on one line ("Tài sản ròng" is
      // the longest); narrow phones or large text get two.
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final columns = (box.maxWidth - 4 - 3 * 8) / 4 >= 78 * scale ? 4 : 2;
      // Rows of equal height: a name that wraps ("Loans and debts")
      // must not make its tile taller than the others.
      return FreevaCard(
        list: true,
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
        child: Column(
          children: [
            for (var i = 0; i < cells.length; i += columns) ...[
              if (i > 0) const SizedBox(height: 8),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var k = 0; k < columns; k++) ...[
                      if (k > 0) const SizedBox(width: 8),
                      Expanded(
                        child: i + k < cells.length
                            ? _Tile(cell: cells[i + k])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    },
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.cell});
  final ManageCell cell;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = cell.tint;
    // Flat tile: the shadow belongs to the one card around all eight.
    return Semantics(
      label: cell.title,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(FreevaRadius.md),
        onTap: () => context.push(cell.route),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
          child: ExcludeSemantics(
            child: Column(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SizedBox.square(
                    dimension: 40,
                    child: Icon(cell.icon, size: 18, color: fg),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  cell.title,
                  textAlign: TextAlign.center,
                  style: FreevaTypography.label.copyWith(
                    fontWeight: FontWeight.w600,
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
