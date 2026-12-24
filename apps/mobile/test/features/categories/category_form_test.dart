import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/categories/domain/finance_category.dart';
import 'package:mobile/features/categories/presentation/viewmodels/category_form.dart';

import 'e1_stub.dart';

void main() {
  final all = canvasCategories();
  FinanceCategory byId(String id) => all.firstWhere((c) => c.id == id);
  CategoryForm form({
    FinanceCategory? category,
    CategoryKind tab = CategoryKind.expense,
  }) => CategoryForm(clientId: 'c', tabKind: tab, category: category);

  test('new category is a main one with the tab kind; a name is needed', () {
    final f = form(tab: CategoryKind.income);
    expect(f.build('  '), isNull);
    expect(f.errors, {CategoryFormError.name});
    final draft = f.build(' Thưởng Tết ')!;
    expect(
      (draft.name, draft.kind, draft.parentId),
      ('Thưởng Tết', CategoryKind.income, null),
    );
  });

  test('editing keeps the parent, colour and icon', () {
    final draft = form(category: byId('snack')).build('Ăn vặt')!;
    expect(
      (draft.parentId, draft.colorToken, draft.iconToken),
      ('food', 'color.brand.accent', 'food'),
    );
  });
}
