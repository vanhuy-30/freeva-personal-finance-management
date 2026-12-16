import 'overview.dart';

/// One row of "Bắt đầu nào", in the order the card shows them.
enum ChecklistStep { wallet, expense, debt, assets, budget, goal, pin }

/// "Bắt đầu nào" on Overview for someone who has not set up yet. Everyone
/// adds wallets, records a first expense and locks the app with a PIN; the
/// goals picked at onboarding add a row each: debt → "Ghi khoản nợ đang có",
/// assets → "Thêm tài sản đang có", budget → "Đặt ngân sách tháng", save →
/// "Đặt mục tiêu tiết kiệm". Worked out from real data plus choices kept on
/// the phone: "Để sau" on the PIN step, "Không có" on the debt and assets
/// steps, and ✕ on the card.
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
    Set<String> goals = const {},
    Set<String> skipped = const {},
    bool hasDebt = false,
    bool hasGoal = false,
  }) {
    final steps = [
      ChecklistStep.wallet,
      ChecklistStep.expense,
      if (goals.contains('debt')) ChecklistStep.debt,
      if (goals.contains('assets')) ChecklistStep.assets,
      if (goals.contains('budget')) ChecklistStep.budget,
      if (goals.contains('save')) ChecklistStep.goal,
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

  /// Nothing to show yet (no wallet or nothing recorded): Overview keeps to
  /// the first-run layout. With only later steps left, the full Overview
  /// shows with the card under the balance.
  bool get firstRunLayout => visible && (!walletDone || !expenseDone);
}
