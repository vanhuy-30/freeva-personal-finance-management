import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/widgets/glyph_icon.dart';
import '../../../../core/widgets/balances_hidden_scope.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/money/display_converted.dart';
import '../../../../core/widgets/converted_note.dart';
import '../../../../core/widgets/freeva_button_style.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/money_display.dart';
import '../../../wallets/domain/wallet.dart';
import '../../domain/transaction.dart';
import '../viewmodels/transaction_view_model.dart';
import 'delete_circle_button.dart';
import 'expense_action_card.dart';
import 'transaction_detail_card.dart';
import 'transaction_naming.dart';

enum DetailAction {
  edit,
  copy,
  delete,

  /// "Ghi hoàn tiền" on an expense (`MOB-P3-008`).
  refund,

  /// "Hoàn cho …" on a refund: opens the expense it belongs to.
  openOriginal,

  /// "Chuyển thành trả góp" on a card expense without a plan (`MOB-P3-009`).
  installment,

  /// "Xem lịch trả góp" on an expense with an active plan.
  openInstallment,
}

/// "Chuyển thành trả góp" shows on a live expense on a credit wallet that
/// has no plan yet (the API allows one plan per purchase).
bool canSplitIntoInstallments(TransactionBundle bundle, List<Wallet> wallets) {
  if (bundle.type != TransactionType.expense || bundle.deleted) return false;
  if (bundle.installmentPlanId != null) return false;
  final id = bundle.legs.first.accountId;
  final wallet = wallets.where((w) => w.id == id).firstOrNull;
  return wallet != null &&
      !wallet.archived &&
      wallet.draft.type == WalletType.credit;
}

class TransactionDetailBody extends StatefulWidget {
  const TransactionDetailBody({
    required this.model,
    required this.bundle,
    required this.naming,
    super.key,
  });

  final TransactionViewModel model;
  final TransactionBundle bundle;
  final TransactionNaming naming;

  @override
  State<TransactionDetailBody> createState() => _TransactionDetailBodyState();
}

class _TransactionDetailBodyState extends State<TransactionDetailBody> {
  TransactionViewModel get model => widget.model;
  TransactionBundle get bundle => widget.bundle;
  TransactionNaming get naming => widget.naming;

  /// The expense a refund belongs to, for "Hoàn cho …": from the loaded
  /// list when it is there, else read once from the API.
  late final Future<TransactionBundle?>? original = _original();

  Future<TransactionBundle?>? _original() {
    final id = bundle.refundOfId;
    if (bundle.type != TransactionType.refund || id == null) return null;
    final loaded = model.rows.where((r) => r.id == id).firstOrNull;
    return loaded != null ? Future.value(loaded) : model.open(id);
  }

  bool get _hasPlan =>
      bundle.type == TransactionType.expense &&
      !bundle.deleted &&
      bundle.installmentPlanId != null;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final label = naming.label(bundle);
    final digits =
        model.currencies
            .where((x) => x.code == label.currency)
            .map((x) => x.minorDigits)
            .firstOrNull ??
        0;
    void close(DetailAction a) => Navigator.of(context).pop(a);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Board: centred icon 52, name 15/500, amount moneyL; 4 above.
        Padding(
          padding: const EdgeInsets.only(top: FreevaSpace.s1),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.bgSubtle,
                ),
                child: GlyphIcon(
                  label.icon,
                  emoji: label.emoji,
                  size: FreevaSize.icon,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                label.title,
                textAlign: TextAlign.center,
                style: FreevaTypography.body.copyWith(
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              MoneyDisplay(
                minor: label.minor,
                currency: label.currency,
                minorDigits: digits,
                tone: label.tone,
                sensitive: label.sensitive,
                style: FreevaTypography.moneyL,
              ),
              _ConvertedLine(model: model, bundle: bundle),
            ],
          ),
        ),
        const SizedBox(height: FreevaSpace.s5),
        FutureBuilder<TransactionBundle?>(
          future: original,
          builder: (context, snapshot) {
            final from = snapshot.data;
            return TransactionDetailCard(
              bundle: bundle,
              label: label,
              naming: naming,
              today: model.today(),
              digits: digits,
              refundOf: from == null ? null : naming.label(from).title,
              onOpenOriginal: from == null
                  ? null
                  : () => close(DetailAction.openOriginal),
            );
          },
        ),
        if (_hasPlan ||
            (model.canWrite &&
                (bundle.refundable > BigInt.zero ||
                    canSplitIntoInstallments(bundle, model.wallets)))) ...[
          const SizedBox(height: FreevaSpace.s4),
          ExpenseActionCard(
            onRefund: model.canWrite && bundle.refundable > BigInt.zero
                ? () => close(DetailAction.refund)
                : null,
            onInstallment:
                model.canWrite &&
                    canSplitIntoInstallments(bundle, model.wallets)
                ? () => close(DetailAction.installment)
                : null,
            onSchedule: _hasPlan
                ? () => close(DetailAction.openInstallment)
                : null,
          ),
        ],
        const SizedBox(height: FreevaSpace.s5),
        // The API refuses edits on a debt leg: it would break the remaining.
        if (bundle.type == TransactionType.debt ||
            bundle.type == TransactionType.investment)
          Text(
            bundle.type == TransactionType.debt
                ? s.txDebtReadOnly
                : s.txInvestmentReadOnly,
            textAlign: TextAlign.center,
            style: FreevaTypography.bodyS.copyWith(color: c.textSecondary),
          )
        // A refund only deletes (owner, MOB-P3-008): one wide red-outline
        // button instead of a lone circle.
        else if (bundle.type == TransactionType.refund)
          _ActionButton(
            label: s.txDetailDelete,
            icon: LucideIcons.trash,
            variant: FreevaButtonVariant.secondary,
            danger: true,
            onPressed: () => close(DetailAction.delete),
          )
        else
          Row(
            children: [
              DeleteCircleButton(
                label: s.txDetailDelete,
                onPressed: () => close(DetailAction.delete),
              ),
              // An adjustment cannot be copied: only "Khớp số dư" writes one.
              if (bundle.type != TransactionType.adjustment) ...[
                const SizedBox(width: FreevaSpace.s2),
                Expanded(
                  child: _ActionButton(
                    label: s.txDetailCopy,
                    icon: LucideIcons.copy,
                    variant: FreevaButtonVariant.secondary,
                    onPressed: () => close(DetailAction.copy),
                  ),
                ),
              ],
              const SizedBox(width: FreevaSpace.s2),
              Expanded(
                child: _ActionButton(
                  label: s.txDetailEdit,
                  icon: LucideIcons.penLine,
                  variant: FreevaButtonVariant.ink,
                  onPressed: () => close(DetailAction.edit),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// 52 action of the detail sheet: 18 icon, 8 gap, 15/600, no side padding
/// (board `.act`), so "Sao chép" fits beside the delete circle.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.variant,
    required this.onPressed,
    this.danger = false,
  });

  final String label;
  final IconData icon;
  final FreevaButtonVariant variant;
  final VoidCallback onPressed;

  /// Red text and outline (delete).
  final bool danger;

  @override
  Widget build(BuildContext context) => PressScale(
    child: TextButton(
      onPressed: onPressed,
      style: freevaButtonStyle(context.colors, variant, FreevaButtonSize.m)
          .copyWith(
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: FreevaSpace.s2),
            ),
            foregroundColor: danger
                ? WidgetStatePropertyAll(context.colors.statusDanger)
                : null,
            side: danger
                ? WidgetStatePropertyAll(
                    BorderSide(color: context.colors.borderDanger),
                  )
                : null,
          ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: FreevaSize.iconSm),
          const SizedBox(width: FreevaSpace.s2),
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    ),
  );
}

/// The amount in the profile currency with the typed rate, once the server
/// answers. Nothing is drawn while loading, when it fails, or when there is
/// no exact conversion.
class _ConvertedLine extends StatefulWidget {
  const _ConvertedLine({required this.model, required this.bundle});

  final TransactionViewModel model;
  final TransactionBundle bundle;

  @override
  State<_ConvertedLine> createState() => _ConvertedLineState();
}

class _ConvertedLineState extends State<_ConvertedLine> {
  late final Future<DisplayConverted?> converted = widget.model.convertedFor(
    widget.bundle,
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<DisplayConverted?>(
    future: converted,
    builder: (context, snapshot) {
      final value = snapshot.data;
      if (value == null) return const SizedBox.shrink();
      final digits =
          widget.model.currencies
              .where((x) => x.code == value.currency)
              .map((x) => x.minorDigits)
              .firstOrNull ??
          0;
      return Padding(
        padding: const EdgeInsets.only(top: FreevaSpace.s2),
        child: ConvertedNote(
          value: value,
          from: widget.bundle.legs.first.currencyCode,
          minorDigits: digits,
          hidden:
              widget.bundle.type != TransactionType.expense &&
              widget.bundle.type != TransactionType.transfer &&
              BalancesHiddenScope.of(context),
          textAlign: TextAlign.center,
        ),
      );
    },
  );
}
