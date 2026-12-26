import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../domain/category_rules.dart';
import '../../domain/finance_category.dart';
import '../../../../core/widgets/swipe_actions.dart';
import 'category_icon_tile.dart';

/// A main category with the names of its subcategories under it. The whole
/// row opens it.
class CategoryGroupRows extends StatelessWidget {
  const CategoryGroupRows({
    required this.group,
    required this.onOpen,
    this.actionsOf,
    super.key,
  });

  final CategoryGroup group;
  final ValueChanged<FinanceCategory> onOpen;

  /// Quick actions behind a swipe to the left; null turns swiping off.
  final List<SwipeAction> Function(FinanceCategory)? actionsOf;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final parent = group.parent;
    final children = group.children.map((child) => child.name).join(', ');
    final row = Semantics(
      container: true,
      button: true,
      label: [parent.name, if (children.isNotEmpty) children].join(', '),
      onTap: () => onOpen(parent),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onOpen(parent),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Row(
            children: [
              CategoryIconTile(
                iconToken: parent.iconToken,
                colorToken: parent.colorToken,
              ),
              const SizedBox(width: FreevaSpace.s3),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      parent.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FreevaTypography.body.copyWith(
                        fontWeight: FontWeight.w500,
                        color: c.textPrimary,
                      ),
                    ),
                    if (children.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        children,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FreevaTypography.label.copyWith(
                          fontWeight: FontWeight.w400,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: FreevaSpace.s2),
              SizedBox(
                width: FreevaSize.touch,
                child: Icon(
                  LucideIcons.chevronRight,
                  size: FreevaSize.iconChip,
                  color: c.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return actionsOf == null
        ? row
        : SwipeActions(actions: actionsOf!(parent), child: row);
  }
}
