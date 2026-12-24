import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/router/nav_back.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/freeva_icon_button.dart';
import '../../../../core/widgets/freeva_toast.dart';
import '../../../../core/widgets/freeva_top_bar.dart';
import '../../../installments/presentation/viewmodels/installment_view_model.dart';
import '../../../settings/presentation/widgets/balances_hidden_builder.dart';
import '../../../transactions/presentation/viewmodels/transaction_view_model.dart';
import '../../domain/credit_card_status.dart';
import '../../domain/wallet.dart';
import '../viewmodels/wallet_detail_view_model.dart';
import '../viewmodels/wallet_view_model.dart';
import '../widgets/card_payment_sheet.dart';
import '../widgets/detail/wallet_detail_body.dart';
import '../widgets/reconcile_sheet.dart';
import 'wallet_editor_page.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/theme/theme_context.dart';

/// One wallet or credit card (D, màn 3 / 4). Pushed, no bottom nav.
class WalletDetailPage extends StatefulWidget {
  const WalletDetailPage({required this.walletId, super.key});

  final String walletId;

  @override
  State<WalletDetailPage> createState() => _WalletDetailPageState();
}

class _WalletDetailPageState extends State<WalletDetailPage> {
  late final WalletViewModel model = getIt<WalletViewModel>();
  late final TransactionViewModel main = getIt<TransactionViewModel>();
  late final WalletDetailViewModel detail = getIt<WalletDetailViewModel>(
    param1: widget.walletId,
  );
  late final InstallmentViewModel installments = getIt<InstallmentViewModel>();

  /// Plans and "Phải trả kỳ này" of a credit card (`MOB-P3-009`).
  Future<void> _loadCard() async {
    final wallet = model.byId(widget.walletId);
    if (wallet != null) await installments.loadCard(wallet);
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      if (model.wallets.isEmpty) await model.load();
      if (!main.composerReady) await main.load();
      await Future.wait([detail.reload(), _loadCard()]);
    });
  }

  @override
  void dispose() {
    detail.dispose();
    super.dispose();
  }

  /// Balances and history both change after a record, edit or delete.
  Future<void> _refresh() async {
    await Future.wait([model.load(), detail.reload()]);
    await _loadCard();
  }

  /// The sheet covers paying from a wallet in the card's currency; anything
  /// else needs the full transfer form with its rate.
  Future<void> _payCard(Wallet card) async {
    if (cardPaymentSources(model, card).isEmpty) {
      await context.push('/record?type=transfer&to=${card.id}');
      if (mounted) await _refresh();
      return;
    }
    final due = CreditCardStatus.of(card, model.today).nextDue;
    final paid = await showCardPaymentSheet(
      context,
      wallets: model,
      transactions: main,
      card: card,
      period:
          installments.periodDueOf(card)?.amountMinor ??
          (due == null ? null : closedStatementDue(card, due)),
    );
    if (paid != true || !mounted) return;
    showFreevaToast(
      context,
      message: S.of(context).cardPaySaved,
      success: true,
    );
    await _refresh();
  }

  Future<void> _record(WalletRecordAction action) async {
    final id = widget.walletId;
    if (action == WalletRecordAction.payCard) {
      final card = model.byId(id);
      if (card != null) await _payCard(card);
      return;
    }
    await context.push(
      action == WalletRecordAction.transfer
          ? '/record?type=transfer&from=$id'
          : '/record?from=$id',
    );
    if (mounted) await _refresh();
  }

  Future<void> _reconcile(Wallet wallet) async {
    final saved = await showReconcileSheet(context, model, wallet);
    if (!mounted || saved != true) return;
    showFreevaToast(
      context,
      message: S.of(context).walletReconcileDone,
      success: true,
    );
    await _refresh();
  }

  Future<void> _edit(Wallet wallet) async {
    final result = await openWalletEditor(context, model, wallet: wallet);
    if (!mounted) return;
    if (result != WalletEditResult.hidden) {
      await _refresh();
      return;
    }
    // Hidden without asking; the toast undoes it right away.
    final s = S.of(context);
    final id = wallet.id;
    showFreevaToast(
      context,
      message: s.walletHiddenToast(wallet.draft.name),
      actionLabel: s.commonUndo,
      onAction: () {
        final hidden = model.byId(id);
        if (hidden != null && hidden.archived) model.archive(hidden);
      },
    );
    context.popOrGo('/wallets');
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([model, main, detail, installments]),
      builder: (context, _) {
        final wallet = model.byId(widget.walletId);
        void back() => context.popOrGo('/wallets');
        if (wallet == null) {
          return Scaffold(
            appBar: FreevaTopBar(title: s.walletTitle, onLeading: back),
            body: model.busy || model.wallets.isEmpty
                ? Padding(
                    padding: EdgeInsets.fromLTRB(
                      context.screenMargin,
                      FreevaSpace.s2,
                      context.screenMargin,
                      0,
                    ),
                    child: const Column(
                      children: [
                        SkeletonBox(height: 168, radius: FreevaRadius.xl),
                        SizedBox(height: FreevaSpace.s6),
                        SkeletonRows(count: 5),
                      ],
                    ),
                  )
                : Center(child: EmptyState(title: s.walletNotFound)),
          );
        }
        final credit = wallet.draft.type == WalletType.credit;
        return Scaffold(
          appBar: FreevaTopBar(
            title: wallet.draft.name,
            onLeading: back,
            action: FreevaIconButton(
              icon: LucideIcons.penLine,
              iconSize: FreevaSize.iconSm,
              label: credit ? s.walletEditCard : s.walletEdit,
              onPressed: () => _edit(wallet),
            ),
          ),
          body: BalancesHiddenBuilder(
            builder: (context, hidden) => WalletDetailBody(
              wallet: wallet,
              minorDigits: model.currencyOf(wallet)?.minorDigits ?? 0,
              today: model.today,
              hidden: hidden,
              main: main,
              detail: detail,
              onRecord: _record,
              onReconcile: () => _reconcile(wallet),
              onRefresh: _refresh,
              periodDue: credit ? installments.periodDueOf(wallet) : null,
              plans: credit ? installments.plansOf(wallet.id) : const [],
              onOpenPlan: (plan) async {
                await context.push('/installments/${plan.id}');
                if (mounted) await _refresh();
              },
            ),
          ),
        );
      },
    );
  }
}
