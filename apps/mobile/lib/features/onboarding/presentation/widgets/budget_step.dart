import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/currency_catalog.dart';
import '../../../../core/money/money_input_formatter.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_chip.dart';
import '../../../../core/widgets/freeva_picker_field.dart';
import '../../../../core/widgets/freeva_text_field.dart';
import '../../../profile/presentation/widgets/currency_list.dart';
import '../../../wallets/presentation/widgets/wallet_labels.dart';
import '../viewmodels/onboarding_view_model.dart';
import 'onboarding_frame.dart';

/// Screen 2 (board ObBudget, MOB-P6-017): the account currency, picked from
/// where the phone is, and this month's budget with quick amounts.
class BudgetStep extends StatefulWidget {
  const BudgetStep({
    required this.model,
    required this.onNext,
    required this.onSkip,
    required this.onBack,
    super.key,
  });

  final OnboardingViewModel model;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final VoidCallback onBack;

  @override
  State<BudgetStep> createState() => _BudgetStepState();
}

class _BudgetStepState extends State<BudgetStep> {
  final _amount = TextEditingController();
  late String _locale;

  OnboardingViewModel get model => widget.model;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _locale = Localizations.localeOf(context).toString();
    // Back on this screen: the amount typed before is still there.
    _show(model.budgetMinor);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// Without decimals when they are zero ("1.500", not "1.500,00").
  String _text(BigInt minor) {
    final unit = BigInt.from(10).pow(model.digits);
    return minor % unit == BigInt.zero
        ? formatMoneyText(minor ~/ unit, 0, _locale)
        : formatMoneyText(minor, model.digits, _locale);
  }

  void _show(BigInt? minor) => _amount.text = minor == null ? '' : _text(minor);

  Future<void> _pickCurrency() async {
    final picked = await showCurrencySheet(
      context,
      title: S.of(context).walletCurrencyField,
      items: model.currencies,
      selected: model.currency,
    );
    if (picked == null || !mounted) return;
    model.pickCurrency(picked);
    if (model.budgetMinor == null) _amount.clear();
  }

  void _pickAmount(BigInt minor) {
    model.setBudget(minor);
    _show(minor);
  }

  String _chipLabel(S s, BigInt minor) {
    final million = BigInt.from(1000000);
    return model.currency == 'VND' && minor % million == BigInt.zero
        ? s.onbBudgetMillion('${minor ~/ million}')
        : _text(minor);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) {
        final digits = model.digits;
        final symbol = CurrencyCatalog.current.symbol(model.currency);
        final quick = model.quickAmounts;
        return OnboardingFrame(
          step: 2,
          title: s.onbBudgetTitle,
          titleGap: 22,
          onBack: model.saving ? () {} : widget.onBack,
          onSkip: model.saving ? null : widget.onSkip,
          onNext: model.canSaveBudget ? widget.onNext : null,
          loading: model.saving,
          children: [
            const SizedBox(height: FreevaSpace.s6),
            PickerField(
              label: s.walletCurrencyField,
              value: currencyName(s, model.currency) ?? model.currency,
              leading: CurrencySymbolTile(symbol),
              chevronSize: FreevaSize.iconSm,
              onTap: _pickCurrency,
            ),
            const SizedBox(height: 10),
            FreevaTextField(
              label: s.budgetTitle,
              controller: _amount,
              textInputAction: TextInputAction.done,
              suffix: symbol,
              tabular: true,
              keyboardType: TextInputType.numberWithOptions(
                decimal: digits > 0,
              ),
              inputFormatters: [
                MoneyInputFormatter(minorDigits: digits, locale: _locale),
                LengthLimitingTextInputFormatter(20),
              ],
              onChanged: (text) =>
                  model.setBudget(parseGroupedMoney(text, digits, _locale)),
            ),
            if (quick.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final (i, amount) in quick.indexed) ...[
                    if (i > 0) const SizedBox(width: FreevaSpace.s2),
                    Expanded(
                      child: FreevaChip(
                        label: _chipLabel(s, amount),
                        selected: amount == model.budgetMinor,
                        expand: true,
                        onTap: () => _pickAmount(amount),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
