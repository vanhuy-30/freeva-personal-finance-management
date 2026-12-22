import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/budgets/domain/budget.dart';
import 'package:mobile/features/budgets/domain/budget_use_cases.dart';
import 'package:mobile/features/budgets/presentation/viewmodels/budget_view_model.dart';
import 'package:mobile/features/categories/domain/category_repository.dart';
import 'package:mobile/features/server_config/domain/app_limits.dart';
import 'package:mobile/features/settings/domain/settings_repository.dart';

import '../auto_suggest/auto_suggest_fakes.dart' show FakeAuth;
import '../home/fixtures.dart';
import '../home/home_fakes.dart' show FakeProfileViewModel;

class _Cases implements BudgetUseCases {
  BudgetCurrent _month(String from, String to, {bool current = false}) =>
      BudgetCurrent(
        budget: budgetOf(15000000, 5400000, from: from, to: to),
        period: BudgetPeriod(
          from: from,
          to: to,
          timezone: 'Asia/Ho_Chi_Minh',
          fiscalMonthStartDay: 1,
        ),
        pace: current ? paceOf() : null,
      );

  @override
  Future<Either<AuthFailure, BudgetCurrent>> current({
    String? on,
    BudgetApplyTo? applyTo,
  }) async => right(
    on == null
        ? _month('2026-11-01', '2026-11-30', current: true)
        : _month('2026-10-01', '2026-10-31'),
  );

  @override
  Future<Either<AuthFailure, BudgetSummary>> put(BudgetDraft draft) async =>
      right(budgetOf(16000000, 5000000, from: '2026-10-01', to: '2026-10-31'));

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Categories implements CategoryRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future.value(
    left<AuthFailure, Never>(const AuthFailure(AuthError.network)),
  );
}

class _Settings implements SettingsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Limits implements AppLimitsSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => _Rules();
}

class _Rules {
  List<int> get budgetDefaultThresholds => const [80, 100];
}

void main() {
  test('saving a finished month does not show this month\'s pace', () async {
    final model = DefaultBudgetViewModel(
      _Cases(),
      _Categories(),
      FakeProfileViewModel(),
      _Settings(),
      FakeAuth(),
      _Limits(),
    );
    addTearDown(model.dispose);
    await model.load(on: '2026-10-01');
    expect(model.pace, isNull);
    model.setLimit(BigInt.from(16000000));
    expect(await model.save(), isTrue);
    expect(model.pace, isNull);
  });
}
