import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../auth/domain/auth_repository.dart';
import 'category_repository.dart';
import 'category_rules.dart';
import 'finance_category.dart';
import '../../server_config/domain/app_limits.dart';

abstract class CategoryUseCases {
  Future<Either<AuthFailure, CategoryCatalog>> load();
  Future<Either<AuthFailure, CategoryManagement>> manage();
  Future<Either<AuthFailure, FinanceCategory>> save(
    CategoryDraft draft,
    List<FinanceCategory> categories,
    CategoryOptions options, {
    FinanceCategory? category,
    required String clientId,
  });
  Future<Either<AuthFailure, FinanceCategory>> update(
    FinanceCategory category,
    List<FinanceCategory> categories, {
    required bool archived,
  });
  Future<Either<AuthFailure, void>> delete(
    FinanceCategory category,
    List<FinanceCategory> categories, {
    String? replacementCategoryId,
  });
  Future<Either<AuthFailure, int>> usage(FinanceCategory category);

  /// Fires after a category was added, changed, hidden, restored or deleted,
  /// so screens that keep their own copy (the transaction composer) reload.
  Stream<void> get changes;

  /// The server renamed the default categories to the account's new language.
  void renamed();
}

@LazySingleton(as: CategoryUseCases)
class DefaultCategoryUseCases implements CategoryUseCases {
  DefaultCategoryUseCases(this._repository, this._limits);

  /// Server limits (MOB-P5-001).
  final AppLimitsSource _limits;
  final CategoryRepository _repository;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  void renamed() {
    if (!_changes.isClosed) _changes.add(null);
  }

  Future<Either<AuthFailure, T>> _announce<T>(
    Future<Either<AuthFailure, T>> result,
  ) async {
    final done = await result;
    if (done.isRight() && !_changes.isClosed) _changes.add(null);
    return done;
  }

  @override
  Future<Either<AuthFailure, CategoryCatalog>> load() => _repository.load();
  @override
  Future<Either<AuthFailure, CategoryManagement>> manage() =>
      _repository.manage();

  bool _token(String? value, List<String> allowed) =>
      value == null || (value.isNotEmpty && allowed.contains(value));

  bool _stale(FinanceCategory category) =>
      category.version < 1 || category.version >= 2147483647;

  @override
  Future<Either<AuthFailure, FinanceCategory>> save(
    CategoryDraft draft,
    List<FinanceCategory> categories,
    CategoryOptions options, {
    FinanceCategory? category,
    required String clientId,
  }) {
    final name = draft.name.trim();
    if (name.isEmpty ||
        name.length > _limits.requireLimits.categoryNameMaxLength ||
        categoryParentInvalid(draft.parentId, category?.id, categories) ||
        (draft.parentId != category?.parentId &&
            categoryBreaksTwoLevels(draft.parentId, category, categories)) ||
        // An older colour outside the palette may stay as it is.
        (draft.colorToken != category?.colorToken &&
            !_token(draft.colorToken, options.colorTokens)) ||
        (draft.iconToken != category?.iconToken &&
            categoryEmoji(draft.iconToken) == null &&
            !_token(draft.iconToken, options.iconTokens))) {
      return Future.value(left(const AuthFailure(AuthError.invalidInput)));
    }
    if (category != null && _stale(category)) {
      return Future.value(left(const AuthFailure(AuthError.conflict)));
    }
    return _announce(
      _repository.save(draft, category: category, clientId: clientId),
    );
  }

  @override
  Future<Either<AuthFailure, FinanceCategory>> update(
    FinanceCategory category,
    List<FinanceCategory> categories, {
    required bool archived,
  }) {
    if (!category.archived &&
        archived &&
        categoryHasActiveChild(category, categories)) {
      return Future.value(left(const AuthFailure(AuthError.invalidInput)));
    }
    if (_stale(category)) {
      return Future.value(left(const AuthFailure(AuthError.conflict)));
    }
    return _announce(_repository.update(category, archived: archived));
  }

  @override
  Future<Either<AuthFailure, int>> usage(FinanceCategory category) =>
      _repository.usage(category);

  @override
  Future<Either<AuthFailure, void>> delete(
    FinanceCategory category,
    List<FinanceCategory> categories, {
    String? replacementCategoryId,
  }) {
    final replacement = categories
        .where((item) => item.id == replacementCategoryId)
        .firstOrNull;
    if (categoryHasChild(category, categories) ||
        (replacementCategoryId != null &&
            (replacement == null ||
                replacement.archived ||
                replacement.id == category.id))) {
      return Future.value(left(const AuthFailure(AuthError.invalidInput)));
    }
    if (_stale(category)) {
      return Future.value(left(const AuthFailure(AuthError.conflict)));
    }
    return _announce(
      _repository.delete(
        category,
        replacementCategoryId: replacementCategoryId,
      ),
    );
  }
}
