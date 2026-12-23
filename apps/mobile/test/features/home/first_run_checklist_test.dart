import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/home/domain/first_run_checklist.dart';
import 'package:mobile/features/home/domain/overview.dart';
import 'package:mobile/features/onboarding/domain/onboarding_answers.dart';

import 'fixtures.dart';

void main() {
  FirstRunChecklist of({
    bool wallets = true,
    bool rows = true,
    int pending = 0,
    bool hasPin = true,
    bool pinSkipped = false,
    bool hidden = false,
    Set<OnboardingGoal> purposes = const {},
    Set<String> skipped = const {},
    bool hasDebt = false,
    bool hasGoal = false,
    OverviewData? data,
  }) => FirstRunChecklist.of(
    data ?? overview(wallets: wallets ? null : [], rows: rows ? null : []),
    pending: pending,
    hasPin: hasPin,
    pinSkipped: pinSkipped,
    hidden: hidden,
    purposes: purposes,
    skipped: skipped,
    hasDebt: hasDebt,
    hasGoal: hasGoal,
  );

  test('a set-up account with a PIN shows nothing', () {
    expect(of().visible, isFalse);
  });

  test('nothing yet: three steps, a PIN already set counts as done', () {
    final none = of(wallets: false, rows: false, hasPin: false);
    expect(none.visible, isTrue);
    expect((none.done, none.total), (0, 3));
    final withPin = of(wallets: false, rows: false);
    expect((withPin.done, withPin.total), (1, 3));
    expect(withPin.pinDone, isTrue);
  });

  test('a queued expense counts as the first expense', () {
    final list = of(rows: false, pending: 1);
    expect(list.expenseDone, isTrue);
    expect(list.visible, isFalse);
  });

  test('without a PIN the card stays until the PIN step is done', () {
    expect(of(hasPin: false).visible, isTrue);
    expect((of(hasPin: false).done), 2);
  });

  test('MOB-P6-017 one step at a time: wallet, expense, what was picked, '
      'then the PIN', () {
    const purposes = {OnboardingGoal.track, OnboardingGoal.debt};
    final budget = overview(rows: [], budget: budgetOf(15000000, 0));
    expect(
      of(wallets: false, rows: false, hasPin: false, purposes: purposes).next,
      ChecklistStep.wallet,
    );
    expect(
      of(data: budget, hasPin: false, purposes: purposes).next,
      ChecklistStep.expense,
    );
    expect(of(hasPin: false, purposes: purposes).next, ChecklistStep.budget);
    expect(
      of(
        data: overview(budget: budgetOf(15000000, 0)),
        hasPin: false,
        purposes: purposes,
      ).next,
      ChecklistStep.debt,
    );
    expect(of(hasPin: false).next, ChecklistStep.pin);
    expect(of().next, isNull);
  });

  test('without a wallet the card stands in for the balance, until it is '
      'hidden', () {
    expect(of(wallets: false, rows: false).replacesBalance, isTrue);
    expect(of(hasPin: false).replacesBalance, isFalse);
    expect(
      of(wallets: false, rows: false, hidden: true).replacesBalance,
      isFalse,
    );
  });

  test('"Để sau" on the PIN step counts it as done', () {
    final skipped = of(hasPin: false, pinSkipped: true);
    expect(skipped.pinDone, isTrue);
    expect(skipped.visible, isFalse);
    expect(of(wallets: false, hasPin: false, pinSkipped: true).done, 2);
  });

  test('✕ hides the card for good, whatever is left', () {
    expect(
      of(wallets: false, rows: false, hasPin: false, hidden: true).visible,
      isFalse,
    );
  });

  test('onboarding goals add their rows between the expense and the PIN', () {
    final list = of(
      wallets: false,
      rows: false,
      hasPin: false,
      purposes: OnboardingGoal.values.toSet(),
    );
    expect(list.steps, [
      ChecklistStep.wallet,
      ChecklistStep.expense,
      ChecklistStep.budget,
      ChecklistStep.debt,
      ChecklistStep.assets,
      ChecklistStep.goal,
      ChecklistStep.pin,
    ]);
    expect((list.done, list.total), (0, 7));
  });

  test('"Không có" or a real debt completes the debt row', () {
    expect(of(purposes: {OnboardingGoal.debt}).visible, isTrue);
    expect(
      of(purposes: {OnboardingGoal.debt}, skipped: {'debt'}).visible,
      isFalse,
    );
    expect(of(purposes: {OnboardingGoal.debt}, hasDebt: true).visible, isFalse);
    expect(
      of(purposes: {OnboardingGoal.assets}, skipped: {'assets'}).visible,
      isFalse,
    );
  });

  test('budget and saving rows follow what exists', () {
    final budget = of(purposes: {OnboardingGoal.track});
    expect(budget.isDone(ChecklistStep.budget), isFalse);
    expect(
      of(
        purposes: {OnboardingGoal.track},
        data: overview(budget: budgetOf(15000000, 0)),
      ).visible,
      isFalse,
    );
    expect(of(purposes: {OnboardingGoal.save}).visible, isTrue);
    expect(of(purposes: {OnboardingGoal.save}, hasGoal: true).visible, isFalse);
  });
}
