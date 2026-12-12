import 'package:flutter/material.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/amount_entry.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/amount_keypad.dart';
import '../../../../core/widgets/freeva_button.dart';

/// Body of the budget limit sheet: the typed amount, the keypad and "Lưu".
/// Typed in whole units like the record screen; a currency with cents gets
/// the comma key (owner, 12/12).
class BudgetAmountSheet extends StatefulWidget {
  const BudgetAmountSheet({
    required this.title,
    required this.digits,
    required this.onDone,
    super.key,
  });

  final String title;

  /// Minor digits of the budget's currency.
  final int digits;

  /// Called with the amount in minor units on "Lưu".
  final ValueChanged<BigInt> onDone;

  @override
  State<BudgetAmountSheet> createState() => _BudgetAmountSheetState();
}

class _BudgetAmountSheetState extends State<BudgetAmountSheet> {
  var entry = const AmountEntry();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final locale = Localizations.localeOf(context).toString();
    final amount = entry.minor(widget.digits);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.title, style: FreevaTypography.titleL),
        const SizedBox(height: FreevaSpace.s4),
        Text(
          entry.isEmpty ? '0' : entry.display(locale, widget.digits),
          textAlign: TextAlign.center,
          style: FreevaTypography.moneyDisplay.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        const SizedBox(height: FreevaSpace.s4),
        AmountKeypad(
          filled: false,
          decimal: widget.digits > 0,
          onDigits: (keys) =>
              setState(() => entry = entry.type(keys, widget.digits)),
          onDelete: () => setState(() => entry = entry.backspace()),
        ),
        const SizedBox(height: FreevaSpace.s4),
        FreevaButton(
          label: s.budgetSave,
          onPressed: amount <= BigInt.zero ? null : () => widget.onDone(amount),
        ),
      ],
    );
  }
}
