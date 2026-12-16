import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/router/nav_back.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/freeva_top_bar.dart';
import '../../../../core/widgets/money_display.dart';
import '../../../../core/widgets/settings_group.dart';
import '../../../settings/presentation/viewmodels/settings_view_model.dart';
import '../../../wallets/domain/wallet.dart';
import '../../../wallets/presentation/pages/wallet_editor_page.dart';
import '../../../wallets/presentation/viewmodels/wallet_view_model.dart';
import '../../../wallets/presentation/widgets/wallet_labels.dart';
import '../../../wallets/presentation/widgets/wallet_type_icon.dart';

/// "Ví của bạn" from "Bắt đầu nào" (boards ObWallets, ObWalletsFilled): add
/// wallet after wallet by type, then "Xong". The first "Xong" offers to bring
/// in old records once (board ObImport).
class SetupWalletsPage extends StatefulWidget {
  const SetupWalletsPage({
    required this.wallets,
    required this.settings,
    super.key,
  });

  final WalletViewModel wallets;
  final SettingsViewModel settings;

  @override
  State<SetupWalletsPage> createState() => _SetupWalletsPageState();
}

class _SetupWalletsPageState extends State<SetupWalletsPage> {
  WalletViewModel get model => widget.wallets;

  @override
  void initState() {
    super.initState();
    if (model.currencies.isEmpty || model.needsReload) {
      Future.microtask(model.load);
    }
  }

  void _add(WalletType type) => openWalletEditor(context, model, type: type);

  void _done() {
    if (widget.settings.importOffered) {
      context.popOrGo('/home');
    } else {
      context.pushReplacement('/setup/import');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final margin = context.screenMargin;
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) {
        final wallets = model.active;
        return Scaffold(
          appBar: FreevaTopBar(
            title: s.setupWalletsTitle,
            onLeading: () => context.popOrGo('/home'),
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    margin,
                    FreevaSpace.s1,
                    margin,
                    0,
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Semantics(
                        header: true,
                        child: Text(
                          s.setupWalletsHeading,
                          style: FreevaTypography.titleL.copyWith(
                            fontSize: 20,
                            height: 1.4,
                            letterSpacing: -0.3,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    if (wallets.isNotEmpty) ...[
                      const SizedBox(height: FreevaSpace.s3),
                      _WalletList(model: model, wallets: wallets),
                      _Total(model: model, wallets: wallets),
                    ],
                    SectionHeader(
                      wallets.isEmpty
                          ? s.setupWalletsPickType
                          : s.setupWalletsAddMore,
                    ),
                    _TypeGrid(onPick: _add),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  margin,
                  FreevaSpace.s3,
                  margin,
                  28,
                ),
                child: Column(
                  children: [
                    if (wallets.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: FreevaSpace.s4),
                        child: Text(
                          s.setupWalletsNeedOne,
                          textAlign: TextAlign.center,
                          style: FreevaTypography.bodyS.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                    FreevaButton(
                      label: s.setupWalletsDone,
                      size: FreevaButtonSize.l,
                      expand: true,
                      onPressed: wallets.isEmpty ? null : _done,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WalletList extends StatelessWidget {
  const _WalletList({required this.model, required this.wallets});

  final WalletViewModel model;
  final List<Wallet> wallets;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    return FreevaCard(
      list: true,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, w) in wallets.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: c.borderDivider),
            InkWell(
              onTap: () => openWalletEditor(context, model, wallet: w),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 54),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: FreevaSpace.s4,
                    vertical: FreevaSpace.s2,
                  ),
                  child: Row(
                    children: [
                      WalletTypeIcon(
                        type: w.draft.type,
                        size: 32,
                        iconSize: 18,
                      ),
                      const SizedBox(width: FreevaSpace.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              w.draft.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FreevaTypography.body.copyWith(
                                fontWeight: FontWeight.w500,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              walletTypeLabel(s, w.draft.type),
                              style: FreevaTypography.label.copyWith(
                                fontWeight: FontWeight.w400,
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: FreevaSpace.s3),
                      MoneyDisplay(
                        minor: w.balance,
                        currency: w.draft.currency,
                        minorDigits: model.currencyOf(w)?.minorDigits ?? 0,
                        style: FreevaTypography.titleM,
                        showCurrency: false,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Tổng n ví": only when every wallet is in the same currency.
class _Total extends StatelessWidget {
  const _Total({required this.model, required this.wallets});

  final WalletViewModel model;
  final List<Wallet> wallets;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final currency = wallets.first.draft.currency;
    if (wallets.any((w) => w.draft.currency != currency)) {
      return const SizedBox(height: FreevaSpace.s2);
    }
    final total = wallets.fold(BigInt.zero, (sum, w) => sum + w.balance);
    final style = FreevaTypography.bodyM.copyWith(color: c.textSecondary);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, FreevaSpace.s3, 4, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(s.setupWalletsTotal(wallets.length), style: style),
          ),
          MoneyDisplay(
            minor: total,
            currency: currency,
            minorDigits: model.currencyOf(wallets.first)?.minorDigits ?? 0,
            style: style.copyWith(
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeGrid extends StatelessWidget {
  const _TypeGrid({required this.onPick});

  final ValueChanged<WalletType> onPick;

  @override
  Widget build(BuildContext context) {
    const types = WalletType.values;
    return Column(
      children: [
        for (var row = 0; row < types.length; row += 2) ...[
          if (row > 0) const SizedBox(height: FreevaSpace.s2),
          Row(
            children: [
              for (var i = row; i < row + 2; i++) ...[
                if (i > row) const SizedBox(width: FreevaSpace.s2),
                Expanded(
                  child: _TypeTile(
                    type: types[i],
                    onTap: () => onPick(types[i]),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _TypeTile extends StatelessWidget {
  const _TypeTile({required this.type, required this.onTap});

  final WalletType type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final radius = BorderRadius.circular(FreevaRadius.lg);
    return Semantics(
      button: true,
      child: Material(
        color: c.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: c.borderDefault),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: SizedBox(
            height: 72,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  WalletTypeIcon(type: type, size: 32, iconSize: 18),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      walletTypeLabel(s, type),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FreevaTypography.bodyM.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
