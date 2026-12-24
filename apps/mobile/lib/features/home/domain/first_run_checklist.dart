import '../../onboarding/domain/onboarding_answers.dart';
import 'overview.dart';

/// One thing left to set up, in the order Overview asks for them.
enum ChecklistStep { wallet, expense, budget, debt, assets, goal, pin }

/// What is left to set up on Overview. Everyone adds wallets, records a first
/// expense and locks the app with a PIN; each purpose picked at onboarding
/// adds a step: track → "Đặt ngân sách tháng", debt → "Ghi khoản nợ đang có",
/// assets → "Thêm tài sản đang có", save → "Đặt mục tiêu tiết kiệm". Worked
/// out from real data plus choices kept on the phone: "Để sau" on the PIN
/// step, "Không có" on the debt and assets steps, and ✕ on the card.
class FirstRunChecklist {
  const FirstRunChecklist({
    required this.steps,
    required this.completed,
    this.hidden = false,
  });

  factory FirstRunChecklist.of(
    OverviewData data, {
    required int pending,
    required bool hasPin,
    bool pinSkipped = false,
    bool hidden = false,
    Iterable<OnboardingGoal> purposes = const [],
    Set<String> skipped = const {},
    bool hasDebt = false,
    bool hasGoal = false,
  }) {
    final steps = [
      ChecklistStep.wallet,
      ChecklistStep.expense,
      if (purposes.contains(OnboardingGoal.track)) ChecklistStep.budget,
      if (purposes.contains(OnboardingGoal.debt)) ChecklistStep.debt,
      if (purposes.contains(OnboardingGoal.assets)) ChecklistStep.assets,
      if (purposes.contains(OnboardingGoal.save)) ChecklistStep.goal,
      ChecklistStep.pin,
    ];
    bool isDone(ChecklistStep step) => switch (step) {
      ChecklistStep.wallet => data.wallets.isNotEmpty,
      // Anything recorded counts, including what still waits to sync.
      ChecklistStep.expense => data.recent.isNotEmpty || pending > 0,
      ChecklistStep.debt =>
        hasDebt ||
            (data.loans?.isNotEmpty ?? false) ||
            skipped.contains(step.name),
      ChecklistStep.assets =>
        (data.investments?.totals.isNotEmpty ?? false) ||
            skipped.contains(step.name),
      ChecklistStep.budget => data.budget != null,
      ChecklistStep.goal => hasGoal,
      // "Để sau" counts the step as done; Bảo mật still offers the PIN.
      ChecklistStep.pin => hasPin || pinSkipped,
    };
    return FirstRunChecklist(
      steps: steps,
      completed: {
        for (final step in steps)
          if (isDone(step)) step,
      },
      hidden: hidden,
    );
  }

  final List<ChecklistStep> steps;
  final Set<ChecklistStep> completed;

  /// ✕ was tapped: the card never shows again on this phone.
  final bool hidden;

  bool isDone(ChecklistStep step) => completed.contains(step);
  bool get walletDone => isDone(ChecklistStep.wallet);
  bool get expenseDone => isDone(ChecklistStep.expense);
  bool get pinDone => isDone(ChecklistStep.pin);

  int get total => steps.length;
  int get done => completed.length;

  /// Stays until every step is done (owner, 12/12) or the card is hidden.
  bool get visible => !hidden && done < total;

  /// The step the card asks for now; null when nothing is left.
  ChecklistStep? get next {
    for (final step in steps) {
      if (!isDone(step)) return step;
    }
    return null;
  }

  /// MOB-P6-017: without a wallet there is no balance to show, so the card
  /// takes its place.
  bool get replacesBalance => visible && !walletDone;
}
