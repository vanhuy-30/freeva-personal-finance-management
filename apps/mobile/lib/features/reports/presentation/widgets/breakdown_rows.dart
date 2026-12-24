import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/money_display.dart';
import '../../domain/report_breakdown.dart';

/// Colour of slice [index]: `data.1` → `data.3`, then `data.4` for "Khác".
Color sliceColor(BuildContext context, int index, BreakdownSlice slice) {
  final c = context.colors;
  if (slice.isOther) return c.data4;
  return [c.data1, c.data2, c.data3][index % 3];
}

String sliceName(S s, BreakdownSlice slice, {bool withCount = false}) =>
    slice.name ??
    (withCount ? s.reportOtherCount(slice.categoryCount) : s.reportOther);

/// One line per slice with its exact amount, and its share when [showShare].
class BreakdownRows extends StatelessWidget {
  const BreakdownRows({
    required this.sensitive,
    required this.slices,
    required this.currency,
    required this.digits,
    required this.onOpen,
    this.showShare = false,
    super.key,
  });

  final List<BreakdownSlice> slices;
  final String currency;
  final int digits;
  final ValueChanged<BreakdownSlice> onOpen;
  final bool showShare;

  /// Income figures, which "ẩn số dư" covers.
  final bool sensitive;

  @override
  Widget build(BuildContext context) {
    // At large text the figures take a line of their own.
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.2;
    final c = context.colors;
    return Column(
      children: [
        for (var i = 0; i < slices.length; i++)
          Semantics(
            button: true,
            container: true,
            child: InkWell(
              onTap: () => onOpen(slices[i]),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                decoration: BoxDecoration(
                  border: i == 0
                      ? null
                      : Border(top: BorderSide(color: c.borderDivider)),
                ),
                child: Row(
                  children: [
                    Dot(sliceColor(context, i, slices[i])),
                    const SizedBox(width: 10),
                    Expanded(
                      child: stacked
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _name(context, slices[i]),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: _figures(context, slices[i]),
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                Expanded(child: _name(context, slices[i])),
                                _figures(context, slices[i]),
                              ],
                            ),
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      LucideIcons.chevronRight,
                      size: FreevaSize.iconXs,
                      color: c.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _name(BuildContext context, BreakdownSlice slice) => Text(
    sliceName(S.of(context), slice, withCount: true),
    style: FreevaTypography.body.copyWith(color: context.colors.textPrimary),
  );

  Widget _figures(BuildContext context, BreakdownSlice slice) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (showShare) ...[
        const SizedBox(width: 10),
        Text(
          '${slice.percent}%',
          style: FreevaTypography.label.copyWith(
            fontWeight: FontWeight.w400,
            color: context.colors.textSecondary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
      const SizedBox(width: 10),
      MoneyDisplay(
        minor: slice.minor,
        currency: currency,
        minorDigits: digits,
        sensitive: sensitive,
        showCurrency: false,
        style: FreevaTypography.titleM,
      ),
    ],
  );
}

class Dot extends StatelessWidget {
  const Dot(this.color, {super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}
