import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/widgets/freeva_toast.dart';
import '../../../settings/presentation/widgets/choice_sheet.dart';
import '../../../transactions/presentation/widgets/composer/rate_dialog.dart';
import '../../domain/overview.dart';
import '../../domain/overview_glance.dart';
import '../../domain/overview_summary.dart';
import '../viewmodels/home_view_model.dart';
import 'balance_error_card.dart';
import 'net_worth_card.dart';
import 'net_worth_parts_sheet.dart';
import 'overview_states.dart';

/// Balance card slot: skeleton (B6), error card (B8) or the net worth card
/// (PA 3).
class BalanceSection extends StatelessWidget {
  const BalanceSection({required this.model, super.key});

  final HomeViewModel model;

  @override
  Widget build(BuildContext context) {
    final data = model.data;
    if (model.status == HomeStatus.loading || data == null) {
      return model.status == HomeStatus.error
          ? BalanceErrorCard(
              onRetry: model.load,
              offline: model.loadFailedOffline,
              pending: model.pending.length,
            )
          : const BalanceSkeleton();
    }
    final summary = balanceSummary(data, model.displayCurrency);
    final main = summary.main.currency;
    final trend = data.netWorthTrend;
    return NetWorthCard(
      summary: summary,
      digitsOf: data.digitsOf,
      hidden: model.balancesHidden,
      onToggleHidden: model.toggleBalances,
      onOpenAssets: () => context.push('/wallets'),
      onShowAssets: () => _showParts(context, summary.main, data, true),
      onShowDebts: () => _showParts(context, summary.main, data, false),
      changeBps: summary.isConverted || trend?.currency != main
          ? null
          : netWorthChangeBps(trend, data.month.period.from),
      investedMinor: data.investments?.totalOf(main)?.currentValueMinor,
      onPickCurrency: !data.multiCurrency || model.currencyChoices.isEmpty
          ? null
          : () => _pickCurrency(context),
      onFixRate: (currency) => _fixRate(context, currency, main),
    );
  }

  /// An older server sends no parts: "Có" and "Nợ" then open their screens.
  void _showParts(
    BuildContext context,
    CurrencyBalance main,
    OverviewData data,
    bool assets,
  ) {
    final parts = main.parts;
    if (parts == null) {
      context.push(assets ? '/wallets' : '/me/debts');
      return;
    }
    showNetWorthPartsSheet(
      context,
      assets: assets,
      parts: parts,
      currency: main.currency,
      digits: data.digitsOf(main.currency),
      hidden: model.balancesHidden,
    );
  }

  Future<void> _pickCurrency(BuildContext context) async {
    final s = S.of(context);
    final picked = await showChoiceSheet<String>(
      context,
      title: s.homeDisplayCurrencyTitle,
      selected: model.displayCurrency,
      options: [for (final code in model.currencyChoices) Choice(code, code)],
    );
    if (picked == null || picked == model.displayCurrency) return;
    if (!context.mounted) return;
    // Back to the profile currency is stored as "no choice".
    final ok = await model.chooseDisplayCurrency(
      picked == model.currency ? null : picked,
    );
    if (!ok && context.mounted) _snack(context, s.homeRateSaveFailed);
  }

  Future<void> _fixRate(BuildContext context, String from, String to) async {
    final s = S.of(context);
    final rate = await showRateDialog(
      context,
      value: '',
      label: s.homeRateInputLabel(from, to),
    );
    if (rate == null || rate.trim().isEmpty) return;
    final ok = await model.saveRate(from, to, rate);
    if (!ok && context.mounted) _snack(context, s.homeRateSaveFailed);
  }

  void _snack(BuildContext context, String text) =>
      showFreevaToast(context, message: text);
}
