import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/l10n/generated/app_localizations.dart';
import '../../../../../core/theme/theme_context.dart';
import '../../../../../core/theme/tokens.g.dart';
import '../../../../../core/widgets/freeva_picker_field.dart';
import '../../../../../core/widgets/freeva_text_field.dart';
import '../../../domain/category_rules.dart';
import '../../viewmodels/category_form.dart';
import '../category_icon_tile.dart';
import '../category_names.dart';
import 'category_quick_icons.dart';
import 'category_color_grid.dart';
import 'category_icon_sheet.dart';
import '../../../../server_config/domain/app_limits.dart';
import '../../../../../core/di/injection.dart';

/// Fields of Thêm / Sửa danh mục: preview + name, colour grid, icons (quick
/// grid when adding, a field when editing), subcategories.
class CategoryFormBody extends StatelessWidget {
  const CategoryFormBody({
    required this.form,
    required this.name,
    required this.colors,
    required this.icons,
    this.subcategories,
    this.actions,
    super.key,
  });

  final CategoryForm form;
  final TextEditingController name;

  /// Palette from `/categories/options`.
  final List<String> colors;

  /// Icons the server accepts (`/categories/options` `iconTokens`, MOB-P5-001).
  final List<String> icons;

  /// Its subcategories; null on a subcategory.
  final Widget? subcategories;

  /// "Ẩn · Xoá" when editing.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    // CatAdd stacks its blocks 14 apart, CatEdit 16.
    final space = form.isNew ? 14.0 : FreevaSpace.s4;
    final gap = SizedBox(height: space);
    Widget label(String text, {double bottom = 10}) => Padding(
      padding: EdgeInsets.only(left: 4, bottom: bottom),
      child: Semantics(
        container: true,
        header: true,
        child: Text(
          text,
          style: FreevaTypography.bodyS.copyWith(
            fontWeight: FontWeight.w600,
            color: c.textSecondary,
          ),
        ),
      ),
    );
    final preview = CategoryIconTile(
      iconToken: form.iconToken,
      colorToken: form.colorToken,
      size: form.isNew ? 60 : 64,
    );
    final nameField = FreevaTextField(
      label: s.categoryName,
      controller: name,
      inputFormatters: [
        LengthLimitingTextInputFormatter(
          getIt<AppLimitsSource>().requireLimits.categoryNameMaxLength,
        ),
      ],
      error: form.errors.contains(CategoryFormError.name)
          ? s.categoryNameMissing
          : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (form.isNew)
          Row(
            children: [
              preview,
              const SizedBox(width: 14),
              Expanded(child: nameField),
            ],
          )
        else ...[
          // The board pads the preview 4 above and below.
          Padding(
            padding: const EdgeInsets.symmetric(vertical: FreevaSpace.s1),
            child: Center(child: preview),
          ),
          gap,
          nameField,
        ],
        // A subcategory shows its parent's colour.
        if (form.category?.parentId == null) ...[
          gap,
          // Swatch rows are 44 touch boxes around 34 dots: 5 of each box sits
          // above the first dot, so the label keeps 10 to the dot.
          label(s.categoryColor, bottom: 5),
          CategoryColorGrid(
            colors: colors,
            selected: form.colorToken,
            onChanged: form.setColor,
          ),
          // …and 5 below the last dot.
          SizedBox(height: space - 5),
        ] else
          gap,
        if (form.isNew) ...[
          label(s.categoryIcon),
          CategoryQuickIcons(
            picked: form.iconToken,
            colorToken: form.colorToken,
            icons: icons,
            onPick: form.setIcon,
          ),
        ] else
          PickerField(
            label: s.categoryIcon,
            // The tile beside it already shows the emoji.
            value: categoryEmoji(form.iconToken) == null
                ? categoryIconLabel(s, form.iconToken)
                : s.categoryEmojiValue,
            chevronSize: FreevaSize.iconSm,
            leading: CategoryIconTile(
              iconToken: form.iconToken,
              colorToken: form.colorToken,
              size: 32,
            ),
            onTap: () async {
              final token = await showCategoryIconSheet(
                context,
                selected: form.iconToken,
                colorToken: form.colorToken,
                available: icons,
              );
              if (token != null) form.setIcon(token);
            },
          ),
        if (subcategories != null) ...[
          SizedBox(height: space + FreevaSpace.s1),
          subcategories!,
        ],
        if (actions != null) ...[
          SizedBox(height: space + FreevaSpace.s1),
          actions!,
        ],
      ],
    );
  }
}
