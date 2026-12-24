import 'package:flutter/foundation.dart';

import '../../domain/finance_category.dart';

enum CategoryFormError { name }

/// State of the add / edit category form (E, màn 2 and 5). A new category is a
/// main one; an edited one keeps its place. The name stays in the page's text
/// field until [build].
class CategoryForm extends ChangeNotifier {
  CategoryForm({
    required this.clientId,
    required CategoryKind tabKind,
    this.category,
  }) : kind = category?.kind ?? tabKind,
       colorToken = category?.colorToken,
       iconToken = category?.iconToken;

  /// Kept for the whole form, so a retried create is not duplicated.
  final String clientId;

  /// Null when adding.
  final FinanceCategory? category;

  /// Tab it is added on.
  final CategoryKind kind;
  String? colorToken;
  String? iconToken;
  Set<CategoryFormError> errors = const {};

  bool get isNew => category == null;

  void setColor(String? value) {
    colorToken = value;
    notifyListeners();
  }

  void setIcon(String? value) {
    iconToken = value;
    notifyListeners();
  }

  /// The draft to save, or null after marking what is missing in [errors].
  CategoryDraft? build(String name) {
    errors = {if (name.trim().isEmpty) CategoryFormError.name};
    notifyListeners();
    if (errors.isNotEmpty) return null;
    return CategoryDraft(
      name: name.trim(),
      parentId: category?.parentId,
      colorToken: colorToken,
      iconToken: iconToken,
      kind: kind,
    );
  }
}
