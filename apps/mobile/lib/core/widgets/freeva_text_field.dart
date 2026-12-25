import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:mobile/core/theme/lucide_icons.g.dart';

import 'glyph_icon.dart';
import '../l10n/generated/app_localizations.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.g.dart';
import 'field_error_hint.dart';
import 'keyboard_dismiss.dart';

/// Data-form field (boards `.fld`): label inside the box, always visible,
/// value 16, at least 60 high. Optional 32 [leadingIcon] tile and a
/// "n/max" counter. Error shows a border, an icon and a hint that says how to
/// fix it. `locked` greys the box and shows `lockedReason` instead of an
/// editable value.
class FreevaTextField extends StatefulWidget {
  const FreevaTextField({
    required this.label,
    this.controller,
    this.hint,
    this.error,
    this.locked = false,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.tabular = false,
    this.maxLines = 1,
    this.suffix,
    this.obscureText = false,
    this.revealable = false,
    this.leadingIcon,
    this.leadingEmoji,
    this.leadingTint,
    this.trailingIcon,
    this.maxLength,
    this.showCounter = false,
    super.key,
  }) : assert(!showCounter || (controller != null && maxLength != null));

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? error;
  final bool locked;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool tabular;
  final int maxLines;

  /// Short unit after the value, such as "₫".
  final String? suffix;

  /// Passwords and PINs: dots instead of characters, no suggestions.
  final bool obscureText;

  /// With [obscureText]: an eye button at the end shows or hides the text.
  final bool revealable;

  /// Glyph in a 32 subtle tile (radius 10) in front of the label and value.
  final IconData? leadingIcon;

  /// Drawn instead of [leadingIcon] when set.
  final String? leadingEmoji;

  /// Fill and glyph colours of the [leadingIcon] tile when it is not the
  /// neutral one (a category's tones).
  final (Color, Color)? leadingTint;

  /// 16 secondary glyph at the end, saying the value can be changed
  /// (LoanPay's pencil).
  final IconData? trailingIcon;

  /// Hard limit on the number of characters.
  final int? maxLength;

  /// Shows "n/[maxLength]" at the bottom right (12, textDisabled). Needs a
  /// [controller] and [maxLength].
  final bool showCounter;

  @override
  State<FreevaTextField> createState() => _FreevaTextFieldState();
}

class _FreevaTextFieldState extends State<FreevaTextField> {
  final _focus = FocusNode();
  bool _revealed = false;

  /// Dots on, unless the eye button revealed the text.
  bool get _hidden => widget.obscureText && !_revealed;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final error = widget.error;
    final focused = _focus.hasFocus;
    final borderColor = error != null
        ? c.inputBorderError
        : focused
        ? c.inputBorderFocus
        : widget.locked
        ? c.borderDivider
        : c.inputBorder;
    final labelColor = error != null ? c.statusDanger : c.textSecondary;
    final valueStyle = FreevaTypography.bodyL.copyWith(
      color: widget.locked ? c.textSecondary : c.textPrimary,
      fontFeatures: widget.tabular
          ? const [FontFeature.tabularFigures()]
          : null,
    );
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: FreevaTypography.label.copyWith(
            fontWeight: FontWeight.w400,
            color: labelColor,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                enabled: !widget.locked,
                keyboardType: widget.keyboardType,
                inputFormatters: widget.inputFormatters,
                textInputAction: widget.textInputAction,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                onTapOutside: dismissKeyboard,
                maxLines: _hidden ? 1 : widget.maxLines,
                maxLength: widget.maxLength,
                obscureText: _hidden,
                enableSuggestions: !_hidden,
                autocorrect: !_hidden,
                style: valueStyle,
                // The box above draws border and fill; the theme's
                // outlined input style must not apply here.
                decoration: InputDecoration(
                  isCollapsed: true,
                  counterText: '',
                  contentPadding: EdgeInsets.zero,
                  filled: false,
                  hintText: widget.hint,
                  hintStyle: valueStyle.copyWith(color: c.textSecondary),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                ),
              ),
            ),
            if (widget.suffix != null)
              Padding(
                padding: const EdgeInsets.only(left: FreevaSpace.s1),
                child: ExcludeSemantics(
                  child: Text(
                    widget.suffix!,
                    style: FreevaTypography.body.copyWith(
                      fontSize: 14,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (widget.showCounter && widget.maxLength != null)
          Padding(
            padding: const EdgeInsets.only(top: FreevaSpace.s1),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _Counter(
                controller: widget.controller!,
                max: widget.maxLength!,
              ),
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: FreevaMotion.fast,
          constraints: const BoxConstraints(minHeight: 60),
          padding: EdgeInsetsDirectional.fromSTEB(
            widget.leadingIcon == null ? 14 : 10,
            FreevaSpace.s2,
            14,
            FreevaSpace.s2,
          ),
          decoration: BoxDecoration(
            color: widget.locked ? c.bgSubtle : c.inputBg,
            borderRadius: BorderRadius.circular(FreevaComponent.inputRadius),
            border: Border.all(
              color: borderColor,
              width: focused || error != null
                  ? FreevaBorder.selected
                  : FreevaBorder.defaultValue,
            ),
            boxShadow: focused && error == null
                ? [
                    BoxShadow(
                      color: c.focusRing.withValues(alpha: .18),
                      spreadRadius: FreevaBorder.focusRing,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              if (widget.leadingIcon != null) ...[
                ExcludeSemantics(
                  child: Container(
                    width: FreevaSize.iconTile,
                    height: FreevaSize.iconTile,
                    decoration: BoxDecoration(
                      color: widget.leadingTint?.$1 ?? c.bgSubtle,
                      borderRadius: BorderRadius.circular(FreevaRadius.xs),
                    ),
                    child: GlyphIcon(
                      widget.leadingIcon!,
                      emoji: widget.leadingEmoji,
                      size: FreevaSize.iconChip,
                      color: widget.leadingTint?.$2 ?? c.textOnWash,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(child: body),
              if (widget.obscureText && widget.revealable)
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: FreevaSize.touch,
                    height: FreevaSize.touch,
                  ),
                  tooltip: _revealed
                      ? S.of(context).passwordHide
                      : S.of(context).passwordShow,
                  onPressed: () => setState(() => _revealed = !_revealed),
                  icon: Icon(
                    _revealed ? LucideIcons.eyeOff : LucideIcons.eye,
                    size: FreevaSize.iconInline,
                    color: c.textSecondary,
                  ),
                )
              else if (widget.trailingIcon != null) ...[
                const SizedBox(width: FreevaSpace.s2),
                ExcludeSemantics(
                  child: Icon(
                    widget.trailingIcon,
                    size: FreevaSize.iconChip,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (error != null) FieldErrorHint(error),
      ],
    );
  }
}

/// "n/max" under a field's value; follows the controller.
class _Counter extends StatelessWidget {
  const _Counter({required this.controller, required this.max});

  final TextEditingController controller;
  final int max;

  @override
  Widget build(BuildContext context) {
    final style = FreevaTypography.label.copyWith(
      fontWeight: FontWeight.w400,
      color: context.colors.textDisabled,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) =>
          Text('${value.text.characters.length}/$max', style: style),
    );
  }
}
