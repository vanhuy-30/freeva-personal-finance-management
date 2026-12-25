import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/di/injection.dart';
import '../../../../../core/l10n/generated/app_localizations.dart';
import '../../../../../core/theme/tokens.g.dart';
import '../../../../../core/widgets/freeva_button.dart';
import '../../../../../core/widgets/freeva_sheet.dart';
import '../../../../../core/widgets/freeva_text_field.dart';
import '../../../../server_config/domain/app_limits.dart';
import 'category_edit_actions.dart';
import 'category_quick_icons.dart';

enum SubcategoryAction { save, hide, delete }

typedef SubcategoryEdit = ({
  SubcategoryAction action,
  String name,
  String? iconToken,
});

/// Add or change one subcategory: only its name and icon, the colour is the
/// parent's. [canHide] / [canDelete] show the actions of an existing one.
/// Null when dismissed.
Future<SubcategoryEdit?> showSubcategorySheet(
  BuildContext context, {
  required String? colorToken,
  required List<String> icons,
  String name = '',
  String? iconToken,
  bool canHide = false,
  bool canDelete = false,
}) => showFreevaSheet<SubcategoryEdit>(
  context: context,
  form: true,
  title: canDelete
      ? S.of(context).categorySubEdit
      : S.of(context).categorySubAdd,
  builder: (_) => _SubcategoryForm(
    colorToken: colorToken,
    icons: icons,
    name: name,
    iconToken: iconToken,
    canHide: canHide,
    canDelete: canDelete,
  ),
);

class _SubcategoryForm extends StatefulWidget {
  const _SubcategoryForm({
    required this.colorToken,
    required this.icons,
    required this.name,
    required this.iconToken,
    required this.canHide,
    required this.canDelete,
  });

  final String? colorToken;
  final List<String> icons;
  final String name;
  final String? iconToken;
  final bool canHide;
  final bool canDelete;

  @override
  State<_SubcategoryForm> createState() => _SubcategoryFormState();
}

class _SubcategoryFormState extends State<_SubcategoryForm> {
  late final _name = TextEditingController(text: widget.name);
  late String? _icon = widget.iconToken;
  var _missing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done(SubcategoryAction action) =>
      Navigator.of(context)
          .pop((action: action, name: _name.text.trim(), iconToken: _icon));

  void _save() {
    if (_name.text.trim().isEmpty) {
      setState(() => _missing = true);
      return;
    }
    _done(SubcategoryAction.save);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FreevaTextField(
          label: s.categoryName,
          controller: _name,
          inputFormatters: [
            LengthLimitingTextInputFormatter(
              getIt<AppLimitsSource>().requireLimits.categoryNameMaxLength,
            ),
          ],
          error: _missing ? s.categoryNameMissing : null,
          onChanged: (_) {
            if (_missing) setState(() => _missing = false);
          },
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: FreevaSpace.s4),
        CategoryQuickIcons(
          picked: _icon,
          colorToken: widget.colorToken,
          icons: widget.icons,
          onPick: (token) => setState(() => _icon = token),
        ),
        const SizedBox(height: FreevaSpace.s5),
        FreevaButton(
          label: s.categorySubSave,
          size: FreevaButtonSize.l,
          expand: true,
          onPressed: _save,
        ),
        if (widget.canDelete) ...[
          const SizedBox(height: FreevaSpace.s2),
          CategoryEditActions(
            onHide: widget.canHide ? () => _done(SubcategoryAction.hide) : null,
            showHide: widget.canHide,
            onDelete: () => _done(SubcategoryAction.delete),
            children: 0,
          ),
        ],
      ],
    );
  }
}
