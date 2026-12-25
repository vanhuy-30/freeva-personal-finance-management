import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../../core/l10n/generated/app_localizations.dart';
import '../../../../../core/theme/theme_context.dart';
import '../../../../../core/theme/tokens.g.dart';
import '../../../../../core/widgets/freeva_card.dart';
import '../category_icon_tile.dart';

typedef SubcategoryItem = ({String id, String name, String? iconToken});

/// Subcategories of the category being added or edited, in its colour: tap to
/// change one, or add another.
class SubcategorySection extends StatelessWidget {
  const SubcategorySection({
    required this.items,
    required this.colorToken,
    required this.onTap,
    required this.onAdd,
    super.key,
  });

  final List<SubcategoryItem> items;
  final String? colorToken;
  final ValueChanged<String> onTap;

  /// Null while a write is running.
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    Widget row({
      required Widget leading,
      required String label,
      required Color color,
      required VoidCallback? onTap,
      Widget? trailing,
    }) => Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            children: [
              leading,
              const SizedBox(width: FreevaSpace.s3),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FreevaTypography.body.copyWith(color: color),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Semantics(
            container: true,
            header: true,
            child: Text(
              s.categorySubTitle,
              style: FreevaTypography.bodyS.copyWith(
                fontWeight: FontWeight.w600,
                color: c.textSecondary,
              ),
            ),
          ),
        ),
        FreevaCard(
          list: true,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              for (final item in items) ...[
                row(
                  leading: CategoryIconTile(
                    iconToken: item.iconToken,
                    colorToken: colorToken,
                    size: 32,
                  ),
                  label: item.name,
                  color: c.textPrimary,
                  onTap: () => onTap(item.id),
                  trailing: Icon(
                    LucideIcons.chevronRight,
                    size: FreevaSize.iconChip,
                    color: c.textMuted,
                  ),
                ),
                Divider(height: 1, color: c.listDivider),
              ],
              row(
                leading: SizedBox.square(
                  dimension: 32,
                  child: Icon(
                    LucideIcons.plus,
                    size: FreevaSize.iconSm,
                    color: c.actionPrimary,
                  ),
                ),
                label: s.categorySubAdd,
                color: c.actionPrimary,
                onTap: onAdd,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
