import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/onboarding/domain/onboarding_answers.dart';
import 'package:mobile/features/onboarding/presentation/viewmodels/onboarding_view_model.dart';
import 'package:mobile/features/profile/domain/profile_use_cases.dart';

import '../../support/server_config_fixture.dart';
import '../profile/fakes.dart';
import 'budget_fakes.dart';

void main() {
  late MemoryProfiles profiles;
  late FakeBudgets budgets;
  late OnboardingViewModel model;

  OnboardingViewModel build({String? zone, String? region}) {
    final model = OnboardingViewModel(
      ProfileUseCases(profiles, testServerConfigModel()),
      budgets,
      limits: testServerConfigModel(),
      timeZone: FixedTimeZone(zone),
      region: region,
    );
    addTearDown(model.dispose);
    return model;
  }

  setUp(() {
    profiles = MemoryProfiles();
    budgets = FakeBudgets();
    model = build(zone: 'Asia/Ho_Chi_Minh', region: 'US');
  });

  group('purposes', () {
    test('any number, saved in the board order', () async {
      model.toggleGoal(OnboardingGoal.assets);
      model.toggleGoal(OnboardingGoal.track);
      model.toggleGoal(OnboardingGoal.debt);
      await model.saveGoals();
      expect(profiles.onboarding.single.toJson(), {
        'goals': ['track', 'debt', 'assets'],
      });
    });

    test('nothing picked sends nothing', () async {
      await model.saveGoals();
      expect(profiles.onboarding, isEmpty);
    });

    test('going back and clearing the picks clears them on the account, and '
        'the same picks are not sent twice', () async {
      model.toggleGoal(OnboardingGoal.save);
      await model.saveGoals();
      await model.saveGoals();
      model.toggleGoal(OnboardingGoal.save);
      await model.saveGoals();
      expect(profiles.onboarding.map((a) => a.toJson()), [
        {
          'goals': ['save'],
        },
        {'goals': <String>[]},
      ]);
    });

    test('a failed save never throws', () async {
      profiles.failure = const AuthFailure(AuthError.network);
      model.toggleGoal(OnboardingGoal.track);
      await model.saveGoals();
      expect(profiles.onboarding, isEmpty);
    });
  });

  group('currency', () {
    test('starts from where the phone is', () async {
      await model.load();
      expect(model.currency, 'VND');
      final tokyo = build(zone: 'Asia/Tokyo', region: 'JP');
      await tokyo.load();
      expect(tokyo.currency, 'JPY');
      expect(tokyo.digits, 0);
      await tokyo.saveCurrency();
      expect(profiles.onboarding.single.currencyCode, 'JPY');
    });

    test('a currency the account already has stays', () async {
      profiles.value = initial.copyWith(currency: 'EUR');
      final model = build(zone: 'Asia/Tokyo');
      await model.load();
      expect(model.currency, 'EUR');
    });

    test('a pick made while the profile loads is kept', () async {
      final hold = Completer<void>();
      profiles.pending = hold.future;
      final loading = model.load();
      model.pickCurrency('USD');
      hold.complete();
      await loading;
      expect(model.currency, 'USD');
    });

    test('is sent only when it changed', () async {
      await model.load();
      expect(await model.saveCurrency(), isTrue);
      expect(profiles.onboarding, isEmpty);
      model.pickCurrency('EUR');
      await model.saveCurrency();
      await model.saveCurrency();
      expect(profiles.onboarding.map((a) => a.toJson()), [
        {'currencyCode': 'EUR'},
      ]);
    });

    test('a pick made while a save is in flight is sent after it', () async {
      await model.load();
      final hold = Completer<void>();
      profiles.onboardingHold = hold.future;
      model.pickCurrency('USD');
      final first = model.saveCurrency();
      model.pickCurrency('VND');
      final second = model.saveCurrency();
      profiles.onboardingHold = null;
      hold.complete();
      await Future.wait([first, second]);
      expect(profiles.onboarding.map((a) => a.currencyCode), ['USD', 'VND']);
    });

    test('a failed save is sent again when setup ends', () async {
      await model.load();
      profiles.failure = const AuthFailure(AuthError.network);
      model.pickCurrency('USD');
      expect(await model.saveCurrency(), isFalse);
      profiles.failure = null;
      expect(await model.saveCurrency(), isTrue);
      expect(profiles.onboarding.map((a) => a.currencyCode), ['USD']);
    });
  });

  group('monthly budget', () {
    test('quick amounts follow the currency; another currency clears the '
        'amount, the same one keeps it', () {
      expect(model.quickAmounts, [
        for (final v in [5000000, 10000000, 15000000, 20000000]) BigInt.from(v),
      ]);
      model.setBudget(BigInt.from(10000000));
      model.pickCurrency('VND');
      expect(model.budgetMinor, BigInt.from(10000000));
      model.pickCurrency('USD');
      expect(model.budgetMinor, isNull);
      expect(model.quickAmounts.first, BigInt.from(100000));
    });

    test('an empty or zero amount cannot be saved', () async {
      expect(model.canSaveBudget, isFalse);
      model.setBudget(BigInt.zero);
      expect(model.canSaveBudget, isFalse);
      expect(await model.saveBudget(), isFalse);
      expect(budgets.puts, isEmpty);
    });

    test('is saved with the default alerts', () async {
      model.setBudget(BigInt.from(10000000));
      expect(await model.saveBudget(), isTrue);
      final draft = budgets.puts.single;
      expect(draft.limitMinor, BigInt.from(10000000));
      expect(draft.alertThresholds, [80, 100]);
      expect(draft.categories, isEmpty);
    });

    test('waits for the currency: the server stores the budget in the account '
        'currency', () async {
      await model.load();
      final hold = Completer<void>();
      profiles.onboardingHold = hold.future;
      model.pickCurrency('USD');
      unawaited(model.saveCurrency());
      model.setBudget(BigInt.from(200000));
      final saving = model.saveBudget();
      await pumpEventQueue();
      expect(model.saving, isTrue);
      expect(model.canSaveBudget, isFalse);
      expect(budgets.puts, isEmpty);
      hold.complete();
      expect(await saving, isTrue);
      expect(model.saving, isFalse);
      expect(budgets.puts, hasLength(1));
    });

    test('no budget is saved when the currency could not be', () async {
      await model.load();
      model.pickCurrency('USD');
      model.setBudget(BigInt.from(200000));
      profiles.failure = const AuthFailure(AuthError.network);
      expect(await model.saveBudget(), isFalse);
      expect(budgets.puts, isEmpty);
      expect(model.budgetMinor, BigInt.from(200000));
      profiles.failure = null;
      expect(await model.saveBudget(), isTrue);
    });

    test('offline fails and keeps the amount', () async {
      budgets.failPut = true;
      model.setBudget(BigInt.from(10000000));
      expect(await model.saveBudget(), isFalse);
      expect(model.budgetMinor, BigInt.from(10000000));
      expect(model.canSaveBudget, isTrue);
    });

    test('a budget already there (the reply to an earlier try was lost) is '
        'replaced', () async {
      budgets.hasBudget = true;
      model.setBudget(BigInt.from(15000000));
      expect(await model.saveBudget(), isTrue);
      expect(budgets.puts.single.limitMinor, BigInt.from(15000000));
      expect(budgets.puts.single.version, 1);
    });
  });
}
