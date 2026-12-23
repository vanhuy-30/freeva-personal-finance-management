import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/freeva_sheet.dart';
import '../../../../core/widgets/money_display.dart';
import '../../../reports/domain/report.dart';

/// What "Có" or "Nợ" is made of, one line per part with its amount and
/// currency. Read-only: each screen keeps a single way in.
Future<void> showNetWorthPartsSheet(
  BuildContext context, {
  required bool assets,
  required NetWorthParts parts,
  required String currency,
  required int digits,
  required bool hidden,
}) {
  final s = S.of(context);
  return showFreevaSheet<void>(
    context: context,
    title: assets ? s.homeAssetsPartsTitle : s.homeDebtsPartsTitle,
    builder: (context) => _PartsBody(
      assets: assets,
      parts: parts,
      currency: currency,
      digits: digits,
      hidden: hidden,
    ),
  );
}

class _PartsBody extends StatelessWidget {
  const _PartsBody({
    required this.assets,
    required this.parts,
    required this.currency,
    required this.digits,
    required this.hidden,
  });

  final bool assets;
  final NetWorthParts parts;
  final String currency;
  final int digits;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final lines = assets
        ? [
            (LucideIcons.walletMinimal, s.netWorthWallets, parts.walletsMinor),
            (LucideIcons.handCoins, s.homePartLent, parts.lentMinor),
            (
              LucideIcons.chartLine,
              s.netWorthInvestments,
              parts.investmentsMinor,
            ),
          ]
        : [
            (LucideIcons.creditCard, s.homePartCards, parts.cardsMinor),
            (LucideIcons.landmark, s.homePartLoans, parts.loansMinor),
            (LucideIcons.handshake, s.homePartBorrowed, parts.borrowedMinor),
          ];
    final shown = [
      for (final line in lines)
        if (line.$3 != BigInt.zero) line,
    ];
    final total = lines.fold(BigInt.zero, (sum, line) => sum + line.$3);
    Widget amount(BigInt minor, {bool bold = false}) => MoneyDisplay(
      minor: minor.abs(),
      currency: currency,
      minorDigits: digits,
      showCurrency: true,
      hidden: hidden,
      style: FreevaTypography.bodyM.copyWith(
        fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: FreevaCard(
        list: true,
        padding: EdgeInsets.zero,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (icon, label, minor) in shown) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: FreevaSpace.s4,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: assets ? c.roleMoneyBg : c.roleNeutralBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: SizedBox.square(
                        dimension: 32,
                        child: Icon(
                          icon,
                          size: 16,
                          color: assets ? c.roleMoney : c.roleNeutral,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        label,
                        style: FreevaTypography.bodyM.copyWith(
                          fontWeight: FontWeight.w500,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    amount(minor),
                  ],
                ),
              ),
              Divider(height: 1, color: c.borderDivider),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: FreevaSpace.s4,
                vertical: 14,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.homePartsTotal,
                      style: FreevaTypography.bodyM.copyWith(
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  amount(total, bold: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
