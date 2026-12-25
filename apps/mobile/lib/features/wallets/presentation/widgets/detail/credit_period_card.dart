import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../core/widgets/balances_hidden_scope.dart';
import '../../../../../core/l10n/generated/app_localizations.dart';
import '../../../../../core/money/money_text.dart';
import '../../../../../core/theme/theme_context.dart';
import '../../../../../core/theme/tokens.g.dart';
import '../../../../../core/widgets/freeva_card.dart';
import '../../../../installments/domain/card_installment.dart';
import '../../../../recurring/presentation/widgets/rec_tag.dart';

/// "Phải trả kỳ này · 25/11" of a card with installments (board `WCredit`):
/// amount 20/600, "Còn N ngày" tag, "Gồm … trả góp · tối thiểu …", then what
/// waits for the next statement.
class CreditPeriodCard extends StatelessWidget {
  const CreditPeriodCard({
    required this.due,
    required this.today,
    required this.minorDigits,
    this.minimum,
    super.key,
  });

  final CardPeriodDue due;
  final DateTime today;
  final int minorDigits;
  final BigInt? minimum;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    String money(BigInt v) =>
        maskMoney(context, formatMoneyText(v, minorDigits, locale));
    final days = DateTime.utc(
      due.dueOn.year,
      due.dueOn.month,
      due.dueOn.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
    final nothingDue = due.amountMinor == BigInt.zero;
    final min = nothingDue ? null : minimum;
    final includes = due.installmentMinor > BigInt.zero && !nothingDue
        ? money(due.installmentMinor)
        : null;
    final detail = switch ((includes, min)) {
      (final part?, final min?) => s.creditIncludes(part, money(min)),
      (final part?, null) => s.creditIncludesNoMin(part),
      (null, final min?) => s.creditMinimumOnly(money(min)),
      (null, null) => null,
    };
    final secondary = FreevaTypography.label.copyWith(
      fontWeight: FontWeight.w400,
      color: c.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return FreevaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        due.paid
                            ? s.creditNextDueOn(
                                DateFormat('dd/MM', locale).format(due.dueOn),
                              )
                            : s.creditDueThisPeriod(
                                DateFormat('dd/MM', locale).format(due.dueOn),
                              ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: secondary,
                      ),
                      // Paid: a big 0 would read as the next bill.
                      if (!due.paid) ...[
                        const SizedBox(height: 2),
                        Text(
                          money(due.amountMinor),
                          maxLines: 1,
                          style: FreevaTypography.titleL.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (due.paid) ...[
                  const SizedBox(width: 8),
                  RecTag(
                    s.creditPaidPeriod,
                    background: c.statusSuccessBg,
                    color: c.statusSuccess,
                  ),
                ] else if (days < 0 && !nothingDue) ...[
                  const SizedBox(width: 8),
                  RecTag(
                    s.creditOverdue,
                    background: c.statusDangerBg,
                    color: c.statusDanger,
                  ),
                ] else if (days >= 0 && !nothingDue) ...[
                  const SizedBox(width: 8),
                  RecTag(
                    s.creditDaysLeftTag(days),
                    background: c.statusWarningBg,
                    color: c.statusWarning,
                  ),
                ],
              ],
            ),
          ),
          if (detail != null) ...[
            const SizedBox(height: 8),
            Text(detail, style: secondary),
          ],
          if (due.nextPeriodMinor > BigInt.zero) ...[
            const SizedBox(height: FreevaSpace.s3),
            Divider(height: 1, color: c.listDivider),
            const SizedBox(height: FreevaSpace.s3),
            MergeSemantics(
              child: Row(
                children: [
                  Expanded(child: Text(s.creditNextPeriod, style: secondary)),
                  const SizedBox(width: FreevaSpace.s2),
                  Text(
                    money(due.nextPeriodMinor),
                    style: FreevaTypography.titleM.copyWith(
                      color: c.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
