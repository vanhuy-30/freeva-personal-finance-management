import 'package:flutter/material.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/currency_catalog.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/freeva_sheet.dart';
import '../../../wallets/presentation/widgets/wallet_labels.dart';
import 'income_band_list.dart';

/// Sheet with [CurrencyList] (board ObBudgetCurrency), used at first run and in
/// Cá nhân. Returns the picked code, or null when closed.
Future<String?> showCurrencySheet(
  BuildContext context, {
  required String title,
  required List<CurrencyInfo> items,
  required String selected,
}) => showFreevaSheet<String>(
  context: context,
  title: title,
  centerTitle: true,
  titleGap: FreevaSpace.s4,
  // The list is longer than the screen: keep some of the page in view.
  topGap: 72,
  builder: (context) => SingleChildScrollView(
    child: CurrencyList(
      items: items,
      selected: selected,
      onPick: (code) => Navigator.of(context).pop(code),
    ),
  ),
);

/// Currencies as one radio list: symbol tile, name, code, radio.
class CurrencyList extends StatelessWidget {
  const CurrencyList({
    required this.items,
    required this.selected,
    required this.onPick,
    super.key,
  });

  /// In the server's order.
  final List<CurrencyInfo> items;
  final String selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    return FreevaCard(
      list: true,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(FreevaComponent.listRadius),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: Column(
            children: [
              for (final (i, item) in items.indexed) ...[
                if (i > 0)
                  Divider(height: 1, thickness: 1, color: c.listDivider),
                RadioRow(
                  label: currencyName(s, item.code) ?? item.code,
                  selected: item.code == selected,
                  onTap: () => onPick(item.code),
                  leading: CurrencySymbolTile(item.symbol ?? item.code),
                  detail: Text(
                    item.code,
                    style: FreevaTypography.bodyS.copyWith(
                      fontWeight: FontWeight.w500,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 32 square, 10 radius, subtle fill, 13/600 symbol (shrunk to fit).
class CurrencySymbolTile extends StatelessWidget {
  const CurrencySymbolTile(this.symbol, {super.key});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.bgSubtle,
          borderRadius: BorderRadius.circular(FreevaRadius.xs),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        // Large text must not push the symbol out of the tile.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            symbol,
            maxLines: 1,
            style: FreevaTypography.bodyS.copyWith(
              fontSize: symbol.length > 2 ? 11 : null,
              fontWeight: FontWeight.w600,
              color: c.textOnWash,
            ),
          ),
        ),
      ),
    );
  }
}
