import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/home/domain/overview_order.dart';
import 'package:mobile/features/onboarding/domain/onboarding_answers.dart';

void main() {
  group('MOB-P6-017 quick actions', () {
    test('no purpose keeps the usual order', () {
      expect(quickActionOrder(const []), QuickAction.values);
    });

    test('record income and transfer stay first, then the picked purposes, '
        'then the rest', () {
      expect(
        quickActionOrder(const [OnboardingGoal.track, OnboardingGoal.debt]),
        [
          QuickAction.income,
          QuickAction.transfer,
          QuickAction.budget,
          QuickAction.debts,
          QuickAction.wallets,
          QuickAction.investments,
          QuickAction.goals,
          QuickAction.netWorth,
        ],
      );
    });

    test('every purpose brings up its own action', () {
      QuickAction third(OnboardingGoal goal) => quickActionOrder([goal])[2];
      expect(third(OnboardingGoal.track), QuickAction.budget);
      expect(third(OnboardingGoal.save), QuickAction.goals);
      expect(third(OnboardingGoal.debt), QuickAction.debts);
      expect(third(OnboardingGoal.assets), QuickAction.investments);
    });

    test('all four purposes: every action once', () {
      final order = quickActionOrder(OnboardingGoal.values);
      expect(order.toSet(), QuickAction.values.toSet());
      expect(order, hasLength(QuickAction.values.length));
    });
  });

  group('MOB-P6-017 small tiles', () {
    test('no purpose, or tracking only, keeps the usual order', () {
      expect(overviewTileOrder(const []), OverviewTile.values);
      expect(
        overviewTileOrder(const [OnboardingGoal.track]),
        OverviewTile.values,
      );
    });

    test('tiles of the picked purposes come first', () {
      expect(overviewTileOrder(const [OnboardingGoal.save]), [
        OverviewTile.goals,
        OverviewTile.upcoming,
        OverviewTile.cards,
        OverviewTile.investments,
      ]);
      expect(
        overviewTileOrder(const [OnboardingGoal.debt, OnboardingGoal.assets]),
        [
          OverviewTile.upcoming,
          OverviewTile.cards,
          OverviewTile.investments,
          OverviewTile.goals,
        ],
      );
    });
  });
}
