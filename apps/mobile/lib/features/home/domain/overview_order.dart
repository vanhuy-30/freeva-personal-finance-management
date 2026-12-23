import '../../onboarding/domain/onboarding_answers.dart';

/// Shortcuts under the balance card, in the order without a purpose. The first
/// four make the top row, the rest open with the chip.
enum QuickAction {
  income,
  transfer,
  wallets,
  investments,
  debts,
  goals,
  budget,
  netWorth,
}

/// Small Overview tiles under the month tile, in the order without a purpose.
enum OverviewTile { upcoming, cards, goals, investments }

/// MOB-P6-017: [QuickAction.income] and [QuickAction.transfer] never move;
/// what the picked [purposes] need comes next, then the rest.
List<QuickAction> quickActionOrder(Iterable<OnboardingGoal> purposes) => [
  ...{
    QuickAction.income,
    QuickAction.transfer,
    for (final purpose in purposes)
      switch (purpose) {
        OnboardingGoal.track => QuickAction.budget,
        OnboardingGoal.save => QuickAction.goals,
        OnboardingGoal.debt => QuickAction.debts,
        OnboardingGoal.assets => QuickAction.investments,
      },
    ...QuickAction.values,
  },
];

/// MOB-P6-017: tiles of the picked [purposes] first, then the rest.
List<OverviewTile> overviewTileOrder(Iterable<OnboardingGoal> purposes) => [
  ...{
    for (final purpose in purposes)
      ...switch (purpose) {
        // Its tile is the month tile, always on top.
        OnboardingGoal.track => const <OverviewTile>[],
        OnboardingGoal.save => const [OverviewTile.goals],
        OnboardingGoal.debt => const [
          OverviewTile.upcoming,
          OverviewTile.cards,
        ],
        OnboardingGoal.assets => const [OverviewTile.investments],
      },
    ...OverviewTile.values,
  },
];
