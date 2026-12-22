import 'package:flutter/material.dart';

import '../../../../core/widgets/balances_hidden_scope.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_input_formatter.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_picker_field.dart';
import '../../../../core/widgets/freeva_sheet.dart';
import '../../../../core/widgets/freeva_text_field.dart';
import '../../../../core/widgets/freeva_toast.dart';
import '../../../../core/widgets/money_display.dart';
import '../../../../core/widgets/settings_group.dart';
import '../../../auth/presentation/widgets/auth_message.dart';
import '../../../net_worth/presentation/widgets/net_worth_labels.dart';
import '../../../settings/presentation/widgets/balances_hidden_builder.dart';
import '../../../transactions/presentation/widgets/composer/date_picker_sheet.dart';
import '../../domain/investment.dart';
import '../viewmodels/investment_view_model.dart';
import 'investment_labels.dart';
import 'investment_wallet_list.dart';
import '../../../wallets/presentation/widgets/editor/form_pair.dart';
import '../../../server_config/domain/app_limits.dart';
import '../../../../core/di/injection.dart';

/// "Rút tiền gửi" (board P.12): the money that comes back (starts at
/// principal plus interest, editable), the day and the wallet. A withdrawal
/// always takes the whole deposit. True once saved.
Future<bool?> showDepositWithdrawSheet(
  BuildContext context,
  InvestmentViewModel model,
  Investment deposit,
) {
  final s = S.of(context);
  return showFreevaSheet<bool>(
    context: context,
    form: true,
    title: s.depositWithdraw,
    builder: (context) => _WithdrawSheet(model: model, deposit: deposit),
  );
}

class _WithdrawSheet extends StatefulWidget {
  const _WithdrawSheet({required this.model, required this.deposit});

  final InvestmentViewModel model;
  final Investment deposit;

  @override
  State<_WithdrawSheet> createState() => _WithdrawSheetState();
}

class _WithdrawSheetState extends State<_WithdrawSheet> {
  final amount = TextEditingController();
  late String? walletId = _wallets.firstOrNull?.id;
  late String on = widget.model.today;
  bool saving = false;
  bool primed = false;

  /// Kept while the sheet is open so a resend never records it twice.
  late final String clientId = widget.model.newClientId();

  InvestmentViewModel get model => widget.model;
  Investment get deposit => widget.deposit;
  int get digits => model.digitsOf(deposit.currencyCode);
  List get _wallets => [
    for (final w in model.wallets)
      if (w.draft.currency == deposit.currencyCode) w,
  ];

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  BigInt? _value(String locale) =>
      parseGroupedMoney(amount.text, digits, locale);

  Future<void> _pickDate() async {
    final picked = await showDatePickerSheet(
      context,
      value: on,
      today: model.today,
    );
    if (picked != null) setState(() => on = picked);
  }

  Future<void> _save(String locale) async {
    final s = S.of(context);
    setState(() => saving = true);
    final ok = await model.withdraw(
      deposit,
      amountMinor: _value(locale)!,
      accountId: walletId!,
      tradedOn: on,
      clientId: clientId,
    );
    if (!mounted) return;
    setState(() => saving = false);
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    final failure = model.failure;
    showFreevaToast(
      context,
      message: failure == null ? s.meSaveError : authFailureText(s, failure),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    if (!primed) {
      primed = true;
      // Principal plus the interest earned up to today (or to maturity).
      amount.text = formatMoneyText(
        deposit.costBasisMinor + deposit.interestOn(model.today),
        digits,
        locale,
      );
    }
    final value = _value(locale);
    final ok =
        !saving && walletId != null && value != null && value > BigInt.zero;
    return BalancesHiddenBuilder(
      builder: (context, hidden) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FreevaTextField(
              label: s.depositReceive,
              textInputAction: TextInputAction.done,
              controller: amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                MoneyInputFormatter(minorDigits: digits, locale: locale),
              ],
              tabular: true,
              suffix: MoneyDisplay.symbolFor(deposit.currencyCode),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            PickerField(
              chevron: false,
              label: s.depositWithdrawDate,
              value: netWorthDate(on, locale, year: true),
              leading: FieldIconTile(
                icon: Icons.calendar_today_outlined,
                background: c.bgSubtle,
                foreground: c.textOnWash,
              ),
              onTap: _pickDate,
            ),
            SectionHeader(s.depositToWallet),
            InvestmentWalletList(
              wallets: [for (final w in _wallets) w],
              selected: walletId,
              digitsOf: model.digitsOf,
              hidden: hidden,
              allowExisting: false,
              onChanged: (id) => setState(() => walletId = id),
            ),
            const SizedBox(height: 16),
            FreevaButton(
              label: value == null
                  ? s.depositWithdraw
                  : s.depositWithdrawButton(
                      '${maskMoney(context, formatMoneyText(value, digits, locale))} ${MoneyDisplay.symbolFor(deposit.currencyCode)}',
                    ),
              size: FreevaButtonSize.l,
              expand: true,
              loading: saving,
              onPressed: ok ? () => _save(locale) : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// "Sửa khoản gửi": name, maturity date and note. True once saved.
Future<bool?> showDepositEditSheet(
  BuildContext context,
  InvestmentViewModel model,
  Investment deposit,
) {
  final s = S.of(context);
  return showFreevaSheet<bool>(
    context: context,
    form: true,
    title: s.depositEditTitle,
    builder: (context) => _EditSheet(model: model, deposit: deposit),
  );
}

class _EditSheet extends StatefulWidget {
  const _EditSheet({required this.model, required this.deposit});

  final InvestmentViewModel model;
  final Investment deposit;

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  final name = TextEditingController();
  final principal = TextEditingController();
  final rate = TextEditingController();
  final note = TextEditingController();
  late String? start = widget.deposit.startDate;
  late String? maturity = widget.deposit.maturityDate;
  String? walletId;
  bool ready = false;
  bool saving = false;

  Investment get deposit => widget.deposit;
  int get digits => widget.model.digitsOf(deposit.currencyCode);

  /// The deposit's one buy: its amount, wallet and day are the deposit's.
  InvestmentTrade? get buy => (widget.model.trades[deposit.id] ?? const [])
      .where((t) => t.side == TradeSide.buy)
      .firstOrNull;

  @override
  void initState() {
    super.initState();
    Future.microtask(_bootstrap);
  }

  Future<void> _bootstrap() async {
    await widget.model.loadWallets();
    if (widget.model.trades[deposit.id] == null) {
      await widget.model.loadTrades([deposit.id]);
    }
    if (!mounted) return;
    final locale = Localizations.localeOf(context).toString();
    final first = buy;
    name.text = deposit.name;
    note.text = deposit.note ?? '';
    principal.text = formatMoneyText(
      first?.amountMinor ?? deposit.costBasisMinor,
      digits,
      locale,
    );
    final bps = deposit.interestRateBps;
    rate.text = bps == null ? '' : depositRateText(bps, locale);
    walletId = first?.accountId;
    setState(() => ready = true);
  }

  @override
  void dispose() {
    for (final c in [name, principal, rate, note]) {
      c.dispose();
    }
    super.dispose();
  }

  BigInt? _principal(String locale) =>
      parseGroupedMoney(principal.text, digits, locale);

  int? _rateBps(String locale) =>
      parseGroupedMoney(rate.text, 2, locale)?.toInt();

  Future<void> _pickDate({required bool maturityDay}) async {
    final picked = await showDatePickerSheet(
      context,
      value: (maturityDay ? maturity : start) ?? widget.model.today,
      today: widget.model.today,
    );
    if (picked == null) return;
    setState(() => maturityDay ? maturity = picked : start = picked);
  }

  Future<void> _pickWallet(bool hidden) async {
    // A sentinel tells "đã có từ trước" (null) from a dismissed sheet.
    const none = '\u0000';
    final picked = await showFreevaSheet<String>(
      context: context,
      title: S.of(context).investmentFromWallet,
      builder: (sheet) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: InvestmentWalletList(
          wallets: [
            for (final w in widget.model.wallets)
              if (w.draft.currency == deposit.currencyCode) w,
          ],
          selected: walletId,
          digitsOf: widget.model.digitsOf,
          hidden: hidden,
          onChanged: (id) => Navigator.of(sheet).pop(id ?? none),
        ),
      ),
    );
    if (picked == null) return;
    setState(() => walletId = picked == none ? null : picked);
  }

  bool _valid(String locale) {
    final p = _principal(locale);
    final bps = _rateBps(locale);
    return ready &&
        !saving &&
        p != null &&
        p > BigInt.zero &&
        bps != null &&
        start != null &&
        maturity != null &&
        maturity!.compareTo(start!) > 0;
  }

  Future<void> _save(String locale) async {
    final s = S.of(context);
    final first = buy;
    final bps = _rateBps(locale)!;
    final amount = _principal(locale)!;
    final text = name.text.trim();
    final changes = DepositChanges(
      interestRateBps: bps != deposit.interestRateBps ? bps : null,
      startDate: start != deposit.startDate ? start : null,
      principalMinor: amount != (first?.amountMinor ?? deposit.costBasisMinor)
          ? amount
          : null,
      walletChanged: first != null && walletId != first.accountId,
      accountId: walletId,
    );
    setState(() => saving = true);
    final noteText = note.text.trim();
    final ok = await widget.model.update(
      deposit,
      // Left empty, the name comes from the term and rate, as when adding.
      name: text.isEmpty
          ? depositAutoName(
              s,
              locale,
              start: start!,
              maturity: maturity,
              rateBps: bps,
            )
          : text,
      note: noteText.isEmpty ? null : noteText,
      maturityDate: maturity,
      deposit: changes.isEmpty ? null : changes,
    );
    if (!mounted) return;
    setState(() => saving = false);
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    final failure = widget.model.failure;
    showFreevaToast(
      context,
      message: failure == null ? s.meSaveError : authFailureText(s, failure),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    if (!ready) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    PickerField date(String label, String? value, VoidCallback onTap) =>
        PickerField(
          chevron: false,
          label: label,
          value: value == null
              ? s.investmentPickDate
              : netWorthDate(value, locale, year: true),
          placeholder: value == null,
          leading: FieldIconTile(
            icon: Icons.calendar_today_outlined,
            background: c.bgSubtle,
            foreground: c.textOnWash,
          ),
          onTap: onTap,
        );
    Widget money(
      String label,
      TextEditingController controller,
      int fractionDigits, {
      String? suffix,
    }) => FreevaTextField(
      label: label,
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        MoneyInputFormatter(minorDigits: fractionDigits, locale: locale),
      ],
      tabular: true,
      suffix: suffix,
      onChanged: (_) => setState(() {}),
    );
    final walletName = widget.model.wallets
        .where((w) => w.id == walletId)
        .firstOrNull
        ?.draft
        .name;
    return BalancesHiddenBuilder(
      builder: (context, hidden) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FreevaTextField(
              label: s.depositPlaceLabel,
              controller: name,
              maxLength: getIt<AppLimitsSource>()
                  .requireLimits
                  .investmentNameMaxLength,
            ),
            const SizedBox(height: 14),
            FormPair(
              first: money(
                s.investmentDepositAmount,
                principal,
                digits,
                suffix: MoneyDisplay.symbolFor(deposit.currencyCode),
              ),
              second: money(s.investmentRate, rate, 2, suffix: '%'),
            ),
            const SizedBox(height: 14),
            FormPair(
              first: date(
                s.investmentDepositDate,
                start,
                () => _pickDate(maturityDay: false),
              ),
              second: date(
                s.investmentMaturity,
                maturity,
                () => _pickDate(maturityDay: true),
              ),
            ),
            const SizedBox(height: 14),
            PickerField(
              label: s.investmentFromWallet,
              value: walletName ?? s.investmentExisting,
              leading: FieldIconTile(
                icon: Icons.account_balance_wallet_outlined,
                background: c.bgSubtle,
                foreground: c.textOnWash,
              ),
              onTap: () => _pickWallet(hidden),
            ),
            const SizedBox(height: 14),
            FreevaTextField(
              label: s.investmentNote,
              controller: note,
              maxLength: getIt<AppLimitsSource>().requireLimits.noteMaxLength,
            ),
            const SizedBox(height: 20),
            FreevaButton(
              label: s.depositEditSave,
              size: FreevaButtonSize.l,
              expand: true,
              loading: saving,
              onPressed: _valid(locale) ? () => _save(locale) : null,
            ),
          ],
        ),
      ),
    );
  }
}
