import 'package:flutter/material.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/currency_catalog.dart';
import '../../../../core/money/money_text.dart';
import '../../../../core/theme/lucide_icons.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/group_more_row.dart';
import '../viewmodels/insights_view_model.dart';
import 'insight_card.dart';
import 'insight_navigation.dart';
import 'insight_text.dart';
import 'insights_sheet.dart';

/// Board MgSpend, "Đáng chú ý": the first two insights as rows, the rest in a
/// sheet.
class InsightHighlights extends StatelessWidget {
  const InsightHighlights({required this.model, super.key});

  static const _shown = 2;

  final InsightsViewModel model;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final digits = CurrencyCatalog.current.digits(model.currencyCode);
    final items = model.items;
    return FreevaCard(
      list: true,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, item) in items.take(_shown).indexed) ...[
            if (i > 0) Divider(height: 1, color: c.borderDivider),
            _Row(
              look: insightLook(c, item),
              title: insightTitle(
                s,
                item,
                (v) => formatMoneyText(v, digits, locale),
              ),
              onTap: () => openInsight(context, item, model.period),
            ),
          ],
          if (items.length > _shown)
            GroupMoreRow(
              label: s.insightsSeeAll(items.length),
              onTap: () => showInsightsSheet(context, model),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.look, required this.title, required this.onTap});

  final (IconData, Color, Color) look;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (icon, background, foreground) = look;
    return Semantics(
      button: true,
      container: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: FreevaSpace.s4,
              vertical: FreevaSpace.s2,
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(FreevaRadius.xs),
                  ),
                  child: Icon(
                    icon,
                    size: FreevaSize.iconChip,
                    color: foreground,
                  ),
                ),
                const SizedBox(width: FreevaSpace.s3),
                Expanded(
                  child: Text(
                    title,
                    style: FreevaTypography.bodyM.copyWith(
                      fontWeight: FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: FreevaSpace.s3),
                Icon(
                  LucideIcons.chevronRight,
                  size: FreevaSize.iconXs,
                  color: c.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
