import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/money/currency_catalog.dart';
import '../../../../core/theme/lucide_icons.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/freeva_icon_button.dart';
import '../../../../core/widgets/freeva_sheet.dart';
import '../viewmodels/insights_view_model.dart';
import 'insight_card.dart';
import 'insight_navigation.dart';

/// Board MgSpendNotes: every insight with its picture, and the way to the
/// suggestion settings. What is tapped opens after the sheet has closed.
Future<void> showInsightsSheet(
  BuildContext context,
  InsightsViewModel model,
) async {
  final open = await showFreevaSheet<Future<void> Function()>(
    context: context,
    builder: (sheet) => ListenableBuilder(
      listenable: model,
      builder: (sheet, _) {
        final s = S.of(sheet);
        final digits = CurrencyCatalog.current.digits(model.currencyCode);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      s.insightsEyebrow,
                      style: FreevaTypography.titleL.copyWith(
                        color: sheet.colors.textPrimary,
                      ),
                    ),
                  ),
                ),
                FreevaIconButton(
                  icon: LucideIcons.settings,
                  iconSize: FreevaSize.iconSm,
                  label: s.insightsSettings,
                  onPressed: () =>
                      Navigator.of(sheet)
                          .pop(() => context.push<void>('/me/auto-suggest')),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Flexible(
              child: model.items.isEmpty
                  ? EmptyState(
                      title: s.insightsEmpty,
                      message: s.insightsEmptyBody,
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      clipBehavior: Clip.none,
                      itemCount: model.items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (_, i) {
                        final item = model.items[i];
                        return InsightCard(
                          item: item,
                          digits: digits,
                          onTap: () => Navigator.of(
                            sheet,
                          ).pop(() => openInsight(context, item, model.period)),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    ),
  );
  if (open != null && context.mounted) await open();
}
