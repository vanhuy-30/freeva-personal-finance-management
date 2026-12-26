import 'package:flutter/material.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_top_bar.dart';
import '../../../auth/presentation/widgets/auth_gate.dart';
import '../../domain/category_rules.dart';
import '../../domain/finance_category.dart';
import '../viewmodels/category_form.dart';
import '../viewmodels/category_view_model.dart';
import '../widgets/category_labels.dart';
import '../widgets/category_delete_flow.dart';
import '../widgets/editor/category_edit_actions.dart';
import '../widgets/editor/category_form_body.dart';
import '../widgets/editor/subcategory_section.dart';
import '../widgets/editor/subcategory_sheet.dart';

enum CategoryEditResult { saved, hidden, deleted }

/// Opens "Thêm danh mục" ([category] null, on the [kind] tab) or "Sửa danh
/// mục" as a modal.
Future<CategoryEditResult?> openCategoryEditor(
  BuildContext context,
  CategoryViewModel model, {
  FinanceCategory? category,
  CategoryKind kind = CategoryKind.expense,
}) {
  if (model.busy || model.needsReload || !model.options.isReady) {
    return Future.value();
  }
  return Navigator.of(context).push<CategoryEditResult>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) =>
          CategoryEditorPage(model: model, category: category, kind: kind),
    ),
  );
}

/// Thêm / Sửa danh mục (E, màn 2 and 5). Locking or signing out closes it
/// and drops the draft.
class CategoryEditorPage extends StatefulWidget {
  const CategoryEditorPage({
    required this.model,
    this.category,
    this.kind = CategoryKind.expense,
    super.key,
  });

  final CategoryViewModel model;
  final FinanceCategory? category;
  final CategoryKind kind;

  @override
  State<CategoryEditorPage> createState() => _CategoryEditorPageState();
}

class _CategoryEditorPageState extends State<CategoryEditorPage> {
  CategoryViewModel get model => widget.model;
  late final CategoryForm form = CategoryForm(
    clientId: model.newClientId(),
    tabKind: widget.kind,
    category: widget.category,
  );
  late final name = TextEditingController(text: widget.category?.name ?? '');

  /// Errors from earlier screens are not this form's; show only after a try.
  bool _tried = false;

  /// Set once the new category exists, when a subcategory after it failed.
  FinanceCategory? _created;

  /// Subcategories of a category that is not saved yet.
  final _pending = <SubcategoryItem>[];

  /// The category being edited, as the list has it now; null while adding.
  FinanceCategory? get _category {
    final saved = widget.category ?? _created;
    if (saved == null) return null;
    return model.categories.where((c) => c.id == saved.id).firstOrNull ?? saved;
  }

  List<FinanceCategory> _children(FinanceCategory parent) =>
      categoryGroups(
        model.categories,
        income: parent.kind == CategoryKind.income,
      ).where((group) => group.parent.id == parent.id).firstOrNull?.children ??
      const [];

  @override
  void initState() {
    super.initState();
    model.addListener(_changed);
  }

  void _changed() {
    // Lock / sign-out clears the options: drop the draft and its version.
    if (model.options.isReady) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    });
  }

  void _close(CategoryEditResult result) {
    if (mounted) Navigator.of(context).pop(result);
  }

  Future<void> _save() async {
    final draft = form.build(name.text);
    if (draft == null) return;
    setState(() => _tried = true);
    final existing = _category;
    if (!await model.save(draft, form.clientId, category: existing)) return;
    if (!mounted) return;
    final parent =
        existing ??
        model.categories.where((c) => c.clientId == form.clientId).firstOrNull;
    if (parent != null && _pending.isNotEmpty) {
      _created = parent;
      for (final child in [..._pending]) {
        if (!await _saveChild(parent, child.id, child.name, child.iconToken)) {
          return;
        }
        if (!mounted) return;
        setState(() => _pending.remove(child));
      }
    }
    _close(CategoryEditResult.saved);
  }

  /// Creates a subcategory of [parent], or updates [child].
  Future<bool> _saveChild(
    FinanceCategory parent,
    String clientId,
    String name,
    String? iconToken, {
    FinanceCategory? child,
  }) => model.save(
    CategoryDraft(
      name: name,
      parentId: child?.parentId ?? parent.id,
      colorToken: child?.colorToken,
      iconToken: iconToken,
      kind: parent.kind,
    ),
    clientId,
    category: child,
  );

  Future<void> _addChild() async {
    final edit = await showSubcategorySheet(
      context,
      colorToken: form.colorToken,
      icons: model.options.iconTokens,
    );
    if (edit == null || !mounted) return;
    final parent = _category;
    if (parent == null) {
      setState(
        () => _pending.add((
          id: model.newClientId(),
          name: edit.name,
          iconToken: edit.iconToken,
        )),
      );
      return;
    }
    setState(() => _tried = true);
    await _saveChild(parent, model.newClientId(), edit.name, edit.iconToken);
  }

  Future<void> _openChild(String id) async {
    final parent = _category;
    final child = model.categories.where((c) => c.id == id).firstOrNull;
    final pending = _pending.indexWhere((item) => item.id == id);
    if (child == null && pending < 0) return;
    // A saved child can have no icon, so no `??` between the two sources.
    final (childName, childIcon) = child != null
        ? (child.name, child.iconToken)
        : (_pending[pending].name, _pending[pending].iconToken);
    final edit = await showSubcategorySheet(
      context,
      colorToken: form.colorToken,
      icons: model.options.iconTokens,
      name: childName,
      iconToken: childIcon,
      canHide: child != null,
      canDelete: true,
    );
    if (edit == null || !mounted) return;
    if (child == null || parent == null) {
      setState(() {
        if (edit.action == SubcategoryAction.delete) {
          _pending.removeAt(pending);
        } else {
          _pending[pending] = (
            id: id,
            name: edit.name,
            iconToken: edit.iconToken,
          );
        }
      });
      return;
    }
    setState(() => _tried = true);
    switch (edit.action) {
      case SubcategoryAction.save:
        await _saveChild(
          parent,
          child.clientId,
          edit.name,
          edit.iconToken,
          child: child,
        );
      case SubcategoryAction.hide:
        await model.archive(child);
      case SubcategoryAction.delete:
        await confirmAndDeleteCategory(context, model, child);
    }
  }

  Future<void> _hide() async {
    setState(() => _tried = true);
    if (await model.archive(_category!)) {
      _close(CategoryEditResult.hidden);
    }
  }

  Future<void> _delete() async {
    setState(() => _tried = true);
    if (await confirmAndDeleteCategory(context, model, _category!)) {
      _close(CategoryEditResult.deleted);
    }
  }

  @override
  void dispose() {
    model.removeListener(_changed);
    form.dispose();
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final margin = context.screenMargin;
    return AuthGate(
      child: ListenableBuilder(
        listenable: Listenable.merge([model, form]),
        builder: (context, _) {
          final category = _category;
          final failure = _tried ? model.failure : null;
          final children = category == null
              ? 0
              : model.categories.where((c) => c.parentId == category.id).length;
          final activeChildren =
              category != null &&
              categoryHasActiveChild(category, model.categories);
          final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
          return Scaffold(
            appBar: FreevaTopBar(
              title: category == null ? s.categoryAdd : s.categoryEdit,
              kind: FreevaTopBarKind.modal,
            ),
            body: Column(
              children: [
                Expanded(
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    // 6 / 8 under the 60 top bar = the board's 14 (add) / 16
                    // (edit) under the close button.
                    padding: EdgeInsets.fromLTRB(
                      margin,
                      category == null ? 6 : FreevaSpace.s2,
                      margin,
                      FreevaSpace.s6,
                    ),
                    children: [
                      CategoryFormBody(
                        form: form,
                        name: name,
                        colors: model.options.colorTokens,
                        icons: model.options.iconTokens,
                        subcategories: category?.parentId != null
                            ? null
                            : SubcategorySection(
                                colorToken: form.colorToken,
                                items: [
                                  if (category != null)
                                    for (final child in _children(category))
                                      (
                                        id: child.id,
                                        name: child.name,
                                        iconToken: child.iconToken,
                                      ),
                                  ..._pending,
                                ],
                                onTap: _openChild,
                                onAdd: model.busy || model.needsReload
                                    ? null
                                    : _addChild,
                              ),
                        actions: category == null
                            ? null
                            : CategoryEditActions(
                                onHide: model.busy || activeChildren
                                    ? null
                                    : _hide,
                                onDelete: model.busy || children > 0
                                    ? null
                                    : _delete,
                                children: children,
                              ),
                      ),
                    ],
                  ),
                ),
                // The save button sits 28 above the screen edge (or the safe
                // area, whichever is lower). In the body, not
                // bottomNavigationBar, so it rides above the keyboard.
                SafeArea(
                  minimum: EdgeInsets.only(bottom: keyboardUp ? 0 : 28),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      margin,
                      FreevaSpace.s2,
                      margin,
                      0,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (failure != null)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: FreevaSpace.s2,
                            ),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                categoryError(s, failure),
                                textAlign: TextAlign.center,
                                style: FreevaTypography.bodyS.copyWith(
                                  color: c.statusDanger,
                                ),
                              ),
                            ),
                          ),
                        FreevaButton(
                          label: category == null
                              ? s.categorySave
                              : s.categorySaveChanges,
                          size: FreevaButtonSize.l,
                          expand: true,
                          loading: model.busy,
                          onPressed: model.busy || model.needsReload
                              ? null
                              : _save,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
