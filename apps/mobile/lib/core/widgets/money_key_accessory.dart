import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';
import '../money/money_input_formatter.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.g.dart';

/// A "000" key above the system keyboard for any amount field.
///
/// The phone's number pad has no `000`, and typing a large amount ("24.000.000")
/// one zero at a time is slow. Wrapped once around the app: while the focused
/// field formats with a [MoneyInputFormatter] of at most [_maxDecimals]
/// decimals (an amount, not a quantity such as "20,1 CCQ"), a slim bar with
/// the key sits on top of the keyboard.
///
/// The bar counts as part of the keyboard: it widens `viewInsets` so pages and
/// sheets lift their content above it, and it sits in the text fields' tap
/// region so pressing it does not close the keyboard.
class MoneyKeyAccessory extends StatefulWidget {
  const MoneyKeyAccessory({required this.child, super.key});

  final Widget child;

  /// Currencies with more decimals are crypto-like quantities: no key.
  static const int _maxDecimals = 3;

  /// Most digits in the whole part after the key; keeps amounts inside the
  /// server's 19-digit minor-unit limit.
  static const int _maxWholeDigits = 15;

  /// Height the bar adds to the keyboard.
  static const double height = 48;

  @override
  State<MoneyKeyAccessory> createState() => _MoneyKeyAccessoryState();
}

class _MoneyKeyAccessoryState extends State<MoneyKeyAccessory> {
  EditableTextState? _field;
  MoneyInputFormatter? _formatter;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_focusChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_focusChanged);
    super.dispose();
  }

  void _focusChanged() {
    final element = FocusManager.instance.primaryFocus?.context;
    EditableTextState? field;
    MoneyInputFormatter? formatter;
    // The focus node sits on the EditableText itself or just inside it.
    final state =
        element is StatefulElement && element.state is EditableTextState
        ? element.state as EditableTextState
        : element?.findAncestorStateOfType<EditableTextState>();
    if (state != null) {
      field = state;
      formatter = state.widget.inputFormatters
          ?.whereType<MoneyInputFormatter>()
          .firstOrNull;
      if (formatter != null &&
          formatter.minorDigits > MoneyKeyAccessory._maxDecimals) {
        formatter = null;
      }
    }
    if (formatter == null) field = null;
    if (field == _field && formatter == _formatter) return;
    // Focus changes during a frame (a field inside a route that is being
    // built): rebuild after it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _field = field;
        _formatter = formatter;
      });
    });
  }

  void _addZeros() {
    final field = _field;
    if (field == null || !field.mounted) return;
    final value = field.textEditingValue;
    final text = value.text;
    final symbols = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    ).symbols;
    // Nothing typed yet or still zero: "000" would be "0". In the decimals:
    // zeros there are cents, not thousands.
    final whole = text.split(symbols.DECIMAL_SEP).first;
    if (text.contains(symbols.DECIMAL_SEP)) return;
    final digits = whole.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty || RegExp(r'^0+$').hasMatch(digits)) return;
    if (digits.length + 3 > MoneyKeyAccessory._maxWholeDigits) return;
    field.userUpdateTextEditingValue(
      TextEditingValue(
        text: '${text}000',
        selection: TextSelection.collapsed(offset: text.length + 3),
      ),
      SelectionChangedCause.keyboard,
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final shown = _field != null && media.viewInsets.bottom > 0;
    if (!shown) return widget.child;
    final c = context.colors;
    return Stack(
      children: [
        MediaQuery(
          data: media.copyWith(
            viewInsets: media.viewInsets.copyWith(
              bottom: media.viewInsets.bottom + MoneyKeyAccessory.height,
            ),
          ),
          child: widget.child,
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: media.viewInsets.bottom,
          height: MoneyKeyAccessory.height,
          child: TextFieldTapRegion(
            child: Material(
              color: c.bgSurface,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: c.borderDefault)),
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: FreevaSpace.s4,
                    ),
                    child: Semantics(
                      button: true,
                      label: S.of(context).moneyKeyThousand,
                      excludeSemantics: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(FreevaRadius.sm),
                        onTap: _addZeros,
                        child: SizedBox(
                          width: 72,
                          height: 36,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: c.bgSubtle,
                              borderRadius: BorderRadius.circular(
                                FreevaRadius.sm,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                '000',
                                style: FreevaTypography.bodyL.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
