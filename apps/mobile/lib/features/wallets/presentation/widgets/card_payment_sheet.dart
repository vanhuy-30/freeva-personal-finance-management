import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_input_formatter.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/balances_hidden_scope.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_chip.dart';
import '../../../../core/widgets/freeva_picker_field.dart';
import '../../../../core/widgets/freeva_sheet.dart';
import '../../../../core/widgets/freeva_toast.dart';
import '../../../../core/widgets/money_display.dart';
import '../../../../core/widgets/sheet_amount_field.dart';
import '../../../investments/presentation/widgets/investment_wallet_list.dart';
import '../../../settings/presentation/widgets/balances_hidden_builder.dart';
import '../../../transactions/domain/transaction.dart';
import '../../../transactions/presentation/viewmodels/transaction_view_model.dart';
import '../../../transactions/presentation/widgets/composer/date_picker_sheet.dart';
import '../../../debts/presentation/widgets/debt_parts.dart';
import '../../domain/card_payment.dart';
import '../../domain/credit_card_status.dart';
import '../../domain/wallet.dart';
import '../viewmodels/wallet_view_model.dart';
import 'editor/form_pair.dart';
import 'wallet_type_icon.dart';

/// Wallets that can pay [card] here: same currency, not another card.
List<Wallet> cardPaymentSources(WalletViewModel model, Wallet card) => [
  for (final w in model.active)
    if (w.id != card.id &&
        w.draft.type != WalletType.credit &&
        w.draft.currency == card.draft.currency)
      w,
];

/// "Trả thẻ" over the card: an amount, the wallet it leaves and the day,
/// saved as a transfer into [card]. [period] is what this period's bill still
/// asks for, when known. True once saved.
Future<bool?> showCardPaymentSheet(
  BuildContext context, {
  required WalletViewModel wallets,
  required TransactionViewModel transactions,
  required Wallet card,
  BigInt? period,
}) => showFreevaSheet<bool>(
  context: context,
  form: true,
  titleGap: 0,
  builder: (context) => SheetTitled(
    title: S.of(context).creditPay,
    child: _CardPaymentSheet(
      wallets: wallets,
      transactions: transactions,
      card: card,
      period: period,
    ),
  ),
);

class _CardPaymentSheet extends StatefulWidget {
  const _CardPaymentSheet({
    required this.wallets,
    required this.transactions,
    required this.card,
    required this.period,
  });

  final WalletViewModel wallets;
  final TransactionViewModel transactions;
  final Wallet card;
  final BigInt? period;

  @override
  State<_CardPaymentSheet> createState() => _CardPaymentSheetState();
}

class _CardPaymentSheetState extends State<_CardPaymentSheet> {
  final amount = TextEditingController();
  late final List<Wallet> sources = cardPaymentSources(
    widget.wallets,
    widget.card,
  );
  late String? walletId = _initialWallet();
  late final String today = widget.wallets.today.toIso8601String().substring(
    0,
    10,
  );
  late String paidOn = today;
  bool saving = false;

  /// Kept while the sheet is open so a resend never records it twice.
  late final List<String> clientIds = [
    widget.transactions.newClientId(),
    widget.transactions.newClientId(),
  ];

  Wallet get card => widget.card;
  int get digits => widget.wallets.currencyOf(card)?.minorDigits ?? 0;
  BigInt get debt => CreditCardStatus.of(card, widget.wallets.today).used;
  Wallet? get wallet => sources.where((w) => w.id == walletId).firstOrNull;

  String? _initialWallet() {
    final usual = widget.transactions.preferredAccountId();
    return (sources.where((w) => w.id == usual).firstOrNull ??
            sources.firstOrNull)
        ?.id;
  }

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  Future<void> _pickWallet(S s, bool hidden) async {
    final picked = await showFreevaSheet<String>(
      context: context,
      title: s.debtFromWalletShort,
      builder: (sheet) => InvestmentWalletList(
        wallets: sources,
        selected: walletId,
        digitsOf: (_) => digits,
        hidden: hidden,
        allowExisting: false,
        onChanged: (id) => Navigator.of(sheet).pop(id),
      ),
    );
    if (picked != null) setState(() => walletId = picked);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePickerSheet(
      context,
      value: paidOn,
      today: today,
    );
    if (picked != null) setState(() => paidOn = picked);
  }

  Future<void> _save(BigInt value) async {
    final from = wallet;
    if (from == null) return;
    setState(() => saving = true);
    final saved = await widget.transactions.save(
      TransactionDraft(
        type: TransactionType.transfer,
        occurredOn: paidOn,
        occurredTime: paidOn == today ? widget.transactions.nowTime() : null,
        accountId: from.id,
        counterAccountId: card.id,
        magnitude: value,
        clientIds: clientIds,
      ),
    );
    if (!mounted) return;
    setState(() => saving = false);
    if (saved) {
      Navigator.of(context).pop(true);
      return;
    }
    showFreevaToast(context, message: S.of(context).transactionError);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final value = parseGroupedMoney(amount.text, digits, locale);
    final ready =
        value != null && value > BigInt.zero && wallet != null && !saving;
    final overpaid = value != null && value > debt;
    final w = wallet;
    String money(BigInt minor) =>
        maskMoney(context, formatMoneyText(minor, digits, locale));
    return BalancesHiddenBuilder(
      builder: (context, hidden) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 2),
            child: Column(
              children: [
                Text(
                  card.draft.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FreevaTypography.bodyS.copyWith(
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                SheetAmountField(
                  controller: amount,
                  digits: digits,
                  locale: locale,
                  symbol: MoneyDisplay.symbolFor(card.draft.currency),
                  onChanged: () => setState(() {}),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: FreevaSpace.s2,
            runSpacing: FreevaSpace.s2,
            children: [
              for (final choice in cardPaymentChoices(
                debt: debt,
                period: widget.period,
                minimum: card.draft.minimumPayment,
              ))
                FreevaChip(
                  label: switch (choice.kind) {
                    CardPaymentKind.period => s.cardPayPeriod(
                      money(choice.amount),
                    ),
                    CardPaymentKind.minimum => s.creditMinimumOnly(
                      money(choice.amount),
                    ),
                    CardPaymentKind.all => s.debtAll(money(choice.amount)),
                  },
                  selected: false,
                  onTap: () => setState(
                    () => amount.text = formatMoneyText(
                      choice.amount,
                      digits,
                      locale,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          FormPair(
            first: PickerField(
              chevron: false,
              label: s.debtFromWalletShort,
              value: w?.draft.name ?? s.recNeedWallet,
              placeholder: w == null,
              leading: w == null
                  ? FieldIconTile(
                      icon: LucideIcons.wallet,
                      background: c.roleMoneyBg,
                      foreground: c.roleMoney,
                    )
                  : WalletTypeIcon(type: w.draft.type, size: 32),
              onTap: () => _pickWallet(s, hidden),
            ),
            second: PickerField(
              chevron: false,
              label: s.debtDate,
              value: paidOn == today
                  ? s.txToday
                  : '${paidOn.substring(8)}/${paidOn.substring(5, 7)}/${paidOn.substring(0, 4)}',
              leading: FieldIconTile(
                icon: LucideIcons.calendar,
                background: c.bgSubtle,
                foreground: c.textOnWash,
              ),
              onTap: _pickDate,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              overpaid ? s.cardPayOver : s.cardPayHint,
              style: FreevaTypography.bodyS.copyWith(
                height: 18 / 13,
                color: c.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 18),
          FreevaButton(
            label: s.debtSave,
            size: FreevaButtonSize.l,
            expand: true,
            loading: saving,
            onPressed: ready ? () => _save(value) : null,
          ),
        ],
      ),
    );
  }
}
