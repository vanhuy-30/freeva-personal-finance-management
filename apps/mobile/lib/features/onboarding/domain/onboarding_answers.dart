import '../../profile/domain/declared_income.dart';

/// What a person uses Freeva for (first-run question 1, any number), in the
/// board's order. It orders the shortcuts and tiles of Overview. Server codes
/// are the names.
enum OnboardingGoal {
  track,
  save,
  debt,
  assets;

  /// Picks stored on the account, in the board's order. Older accounts may
  /// have `budget` (now part of [track]) and `habits` (dropped, MOB-P6-017).
  static List<OnboardingGoal> fromCodes(Iterable<String> codes) => [
    for (final goal in values)
      if (codes.contains(goal.name) ||
          (goal == track && codes.contains('budget')))
        goal,
  ];
}

/// Answers from the first-run questions. Every part is optional: a skipped
/// step sends nothing, and the server keeps what it already has.
class OnboardingAnswers {
  const OnboardingAnswers({this.goals, this.declaredIncome, this.currencyCode});

  final List<OnboardingGoal>? goals;

  /// Income band, in [currencyCode] when set, else the profile currency.
  final DeclaredIncome? declaredIncome;

  /// MOB-P6-005: account currency picked in onboarding; becomes the default.
  final String? currencyCode;

  bool get isEmpty =>
      goals == null && declaredIncome == null && currencyCode == null;

  Map<String, dynamic> toJson() => {
    if (currencyCode != null) 'currencyCode': currencyCode,
    if (goals != null) 'goals': [for (final g in goals!) g.name],
    if (declaredIncome != null) 'declaredIncome': declaredIncome!.toJson(),
  };
}
