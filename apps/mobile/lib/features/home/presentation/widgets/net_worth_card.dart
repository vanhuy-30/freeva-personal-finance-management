import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/balance_card.dart';
import '../../../../core/widgets/balances_hidden_scope.dart';
import '../../../../core/widgets/freeva_icon_button.dart';
import '../../../../core/widgets/money_display.dart';
import '../../domain/overview.dart';
import '../../domain/overview_glance.dart';
import 'convert_notes.dart';
import 'currency_pill.dart';
import 'glance_tile.dart';
import 'net_worth_parts.dart';

/// PA 3 wash card: "Tài sản ròng", the eye, this month's change, other
/// currencies, and the "Có" / "Nợ" boxes. Hiding masks the amounts only.
class NetWorthCard extends StatelessWidget {
  const NetWorthCard({
    required this.summary,
    required this.digitsOf,
    required this.hidden,
    required this.onToggleHidden,
    required this.onOpenAssets,
    required this.onShowAssets,
    required this.onShowDebts,
    this.change,
    this.investedMinor,
    this.onPickCurrency,
    this.onFixRate,
    super.key,
  });

  final BalanceSummary summary;
  final int Function(String currency) digitsOf;
  final bool hidden;
  final VoidCallback onToggleHidden;

  /// The other-currency pills open the wallets.
  final VoidCallback onOpenAssets;

  /// "Có" and "Nợ" show what they are made of.
  final VoidCallback onShowAssets;
  final VoidCallback onShowDebts;

  /// Change since the month started; null hides the tag.
  final NetWorthChange? change;

  /// Investments in the main currency; null when unknown.
  final BigInt? investedMinor;
  final VoidCallback? onPickCurrency;
  final void Function(String currency)? onFixRate;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final main = summary.main;
    final digits = digitsOf(main.currency);
    final change = this.change;
    return WashSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.homeNetWorth,
                  style: FreevaTypography.bodyS.copyWith(
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                    color: c.balanceCardFg,
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(
                  Directionality.of(context) == TextDirection.ltr ? 4 : -4,
                  0,
                ),
                child: FreevaIconButton(
                  kind: FreevaIconButtonKind.onCard,
                  iconSize: FreevaSize.iconChip,
                  icon: hidden ? LucideIcons.eyeOff : LucideIcons.eye,
                  label: hidden ? s.balanceShow : s.balanceHide,
                  onPressed: onToggleHidden,
                ),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: MoneyDisplay(
              minor: main.minor,
              currency: main.currency,
              minorDigits: digits,
              hidden: hidden,
              currencyColor: c.textOnWash,
              style: context.isCompactScreen
                  ? FreevaTypography.moneyDisplayCompact
                  : FreevaTypography.moneyDisplay,
            ),
          ),
          if (change != null) ...[
            const SizedBox(height: FreevaSpace.s1),
            GlanceTag(
              text: s.homeNetWorthChange(switch (change.bps) {
                final bps? => _percent(context, bps.abs()),
                null when hidden => maskedMoney,
                null => formatMoneyText(
                  change.minor.abs(),
                  digits,
                  Localizations.localeOf(context).toString(),
                ),
              }),
              icon: change.minor.isNegative
                  ? LucideIcons.arrowDown
                  : LucideIcons.arrowUp,
              bg: c.bgSurface.withValues(alpha: .8),
              fg: change.minor.isNegative ? c.statusDanger : c.statusSuccess,
            ),
          ],
          for (final other in summary.others)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: CurrencyPill(
                balance: other,
                minorDigits: digitsOf(other.currency),
                hidden: hidden,
                onTap: onOpenAssets,
              ),
            ),
          for (final item in summary.unconverted)
            if (onFixRate != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: ConvertLine(
                  text: unconvertedText(s, item),
                  semanticsLabel: unconvertedText(s, item),
                  onTap: () => onFixRate!(item.currency),
                ),
              ),
          if (onPickCurrency != null &&
              (summary.others.isNotEmpty || summary.unconverted.isNotEmpty))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: ConvertLine(
                text: s.homeDisplayCurrencyAction(main.currency),
                semanticsLabel: s.homeDisplayCurrencyAction(main.currency),
                onTap: onPickCurrency!,
              ),
            ),
          const SizedBox(height: FreevaSpace.s4),
          NetWorthSplit(
            balance: main,
            digits: digits,
            hidden: hidden,
            investedMinor: investedMinor,
            onShowAssets: onShowAssets,
            onShowDebts: onShowDebts,
          ),
        ],
      ),
    );
  }

  static String _percent(BuildContext context, int bps) =>
      '${NumberFormat('#,##0.0', Localizations.localeOf(context).toString()).format(bps / 100)}%';
}
