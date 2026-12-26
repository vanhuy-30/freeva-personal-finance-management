import 'package:flutter/material.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/lucide_icons.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/balances_hidden_scope.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../../recurring/presentation/widgets/rec_tag.dart';

/// From here a category is close to its limit.
const _nearBps = 8000;
const _fullBps = 10000;

/// Bar colour of a category against its limit.
Color budgetUseColor(FreevaColors c, int percentBps) => switch (percentBps) {
  > _fullBps => c.statusDanger,
  >= _nearBps => FreevaPrimitive.amber500,
  _ => c.roleProgress,
};

/// Board MgBudget, "Theo danh mục": the limit, how much of it is used and what
/// is left. Only the limit when [spent] is not known.
class BudgetLimitRow extends StatelessWidget {
  const BudgetLimitRow({
    required this.name,
    required this.limit,
    required this.spent,
    required this.digits,
    required this.onRemove,
    super.key,
  });

  final String name;
  final BigInt limit;
  final BigInt? spent;
  final int digits;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final used = spent;
    String money(BigInt v) =>
        maskMoney(context, formatMoneyText(v, digits, locale));
    return FreevaCard(
      list: true,
      padding: const EdgeInsets.fromLTRB(
        FreevaSpace.s4,
        FreevaSpace.s3,
        FreevaSpace.s1,
        FreevaSpace.s3,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(name, style: FreevaTypography.titleM)),
                    const SizedBox(width: FreevaSpace.s2),
                    Text(money(limit), style: FreevaTypography.titleM),
                  ],
                ),
                if (used != null && limit > BigInt.zero)
                  ..._progress(s, c, money, used),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: s.budgetCategoryRemove(name),
            icon: Icon(LucideIcons.trash2, size: 18, color: c.textSecondary),
          ),
        ],
      ),
    );
  }

  List<Widget> _progress(
    S s,
    FreevaColors c,
    String Function(BigInt) money,
    BigInt used,
  ) {
    final bps = (used * BigInt.from(_fullBps) ~/ limit).toInt();
    final left = limit - used;
    final over = left < BigInt.zero;
    final usedText = s.budgetCategoryUsed('${(bps / 100).round()}');
    final note = FreevaTypography.label.copyWith(
      fontWeight: FontWeight.w400,
      color: c.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return [
      const SizedBox(height: FreevaSpace.s2),
      ExcludeSemantics(
        child: FreevaProgressBar(
          value: bps / _fullBps,
          height: 6,
          color: budgetUseColor(c, bps),
        ),
      ),
      const SizedBox(height: FreevaSpace.s2),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: FreevaSpace.s2,
        runSpacing: FreevaSpace.s1,
        children: [
          if (over)
            RecTag(
              usedText,
              background: c.statusDangerBg,
              color: c.statusDanger,
            )
          else if (bps >= _nearBps)
            RecTag(
              usedText,
              background: c.statusWarningBg,
              color: c.statusWarning,
            )
          else
            Text(usedText, style: note),
          Text(
            over
                ? s.budgetCategoryOver(money(-left))
                : s.budgetCategoryLeft(money(left)),
            style: over
                ? note.copyWith(
                    fontWeight: FontWeight.w600,
                    color: c.statusDanger,
                  )
                : note,
          ),
        ],
      ),
    ];
  }
}
