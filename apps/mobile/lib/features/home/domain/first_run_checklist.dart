import 'overview.dart';

/// "Bắt đầu nào" on Overview for someone who has not set up yet: create a
/// wallet, record a first expense and lock the app with a PIN. Worked out
/// from real data plus two choices kept on the phone: "Để sau" on the PIN
/// step and ✕ on the card.
class FirstRunChecklist {
  const FirstRunChecklist({
    required this.walletDone,
    required this.expenseDone,
    required this.pinDone,
    this.hidden = false,
  });

  factory FirstRunChecklist.of(
    OverviewData data, {
    required int pending,
    required bool hasPin,
    bool pinSkipped = false,
    bool hidden = false,
  }) => FirstRunChecklist(
    walletDone: data.wallets.isNotEmpty,
    // Anything recorded counts, including what still waits to sync.
    expenseDone: data.recent.isNotEmpty || pending > 0,
    // "Để sau" counts the step as done; Bảo mật still offers the PIN.
    pinDone: hasPin || pinSkipped,
    hidden: hidden,
  );

  final bool walletDone;
  final bool expenseDone;
  final bool pinDone;

  /// ✕ was tapped: the card never shows again on this phone.
  final bool hidden;

  int get total => 3;
  int get done =>
      (walletDone ? 1 : 0) + (expenseDone ? 1 : 0) + (pinDone ? 1 : 0);

  /// Stays until every step is done (owner, 12/12) or the card is hidden.
  bool get visible => !hidden && done < total;

  /// Nothing to show yet (no wallet or nothing recorded): Overview keeps to
  /// the first-run layout. With only the PIN left, the full Overview shows
  /// with the card under the balance.
  bool get firstRunLayout => visible && (!walletDone || !expenseDone);
}
