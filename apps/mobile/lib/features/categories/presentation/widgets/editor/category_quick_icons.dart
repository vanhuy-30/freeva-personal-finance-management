import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../../core/l10n/generated/app_localizations.dart';
import '../../../../../core/theme/theme_context.dart';
import '../../../../../core/theme/tokens.g.dart';
import '../../../domain/category_rules.dart';
import '../category_badge.dart';
import '../category_names.dart';
import 'category_icon_cell.dart';
import 'category_icon_sheet.dart';

/// 11 common icons and "…" for the rest and for an emoji. A chosen icon that
/// is not among them takes the first place, so the choice is always visible.
class CategoryQuickIcons extends StatelessWidget {
  const CategoryQuickIcons({
    required this.picked,
    required this.colorToken,
    required this.icons,
    required this.onPick,
    super.key,
  });

  final String? picked;
  final String? colorToken;

  /// Icons the server accepts (`/categories/options` `iconTokens`, MOB-P5-001).
  final List<String> icons;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    // Board quick picks the server still accepts.
    final quick = [
      for (final token in categoryQuickIcons)
        if (icons.contains(token)) token,
    ];
    final tokens = picked == null || quick.contains(picked)
        ? quick
        : [picked!, ...quick.take(quick.length - 1)];
    Future<void> more() async {
      final token = await showCategoryIconSheet(
        context,
        selected: picked,
        colorToken: colorToken,
        available: icons,
      );
      if (token != null) onPick(token);
    }

    return IconGridRows(
      cells: [
        for (final token in tokens)
          CategoryIconCell(
            icon: categoryIcon(token),
            emoji: categoryEmoji(token),
            label: categoryIconLabel(s, token),
            selected: token == picked,
            colorToken: colorToken,
            onTap: () => onPick(token),
          ),
        Semantics(
          container: true,
          button: true,
          label: s.categoryMoreIcons,
          onTap: more,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: more,
            child: Container(
              height: FreevaSize.touch,
              decoration: BoxDecoration(
                color: c.bgSurface,
                borderRadius: BorderRadius.circular(FreevaRadius.smd),
                border: Border.all(color: c.borderDefault),
              ),
              child: Icon(
                LucideIcons.ellipsis,
                size: FreevaSize.iconSm,
                color: c.actionPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
