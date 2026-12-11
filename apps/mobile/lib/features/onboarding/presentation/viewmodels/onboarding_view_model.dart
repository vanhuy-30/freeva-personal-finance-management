import 'package:flutter/foundation.dart';
import 'package:dartz/dartz.dart';

import '../../../auth/domain/auth_repository.dart';

import '../../../profile/domain/declared_income.dart';
import '../../../profile/domain/profile_use_cases.dart';
import '../../../server_config/domain/app_limits.dart';
import '../../../sync/domain/sync_queue.dart';
import '../../domain/onboarding_answers.dart';
import '../../domain/pending_goal_use_cases.dart';
import '../../../../core/money/currency_catalog.dart';

/// Choices on the three first-run questions. Saving is best effort: the
/// answers only personalise the app, so a failed save never holds anyone on
/// a screen.
class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel(
    this._profile,
    this._pending, {
    required this._limits,
    this.today,
  });

  /// Server product numbers (MOB-P5-001).
  final AppLimitsSource _limits;
  final ProfileUseCases _profile;
  final PendingGoalUseCases _pending;

  /// Fixed date for tests; null = device date.
  final DateTime? today;

  /// Server `onboarding.maxGoals` (all six by default).
  int get maxGoals => _limits.requireLimits.onboardingMaxGoals;

  /// Income bands in [currency], from server `onboarding.incomeBands…`.
  List<DeclaredIncome> get incomeBands =>
      incomeBandsFrom(_limits.requireLimits.incomeBoundsFor(currency));

  /// Goal kinds offered on question 3 in display order (server
  /// `onboarding.goalKinds`); `custom` = "Khác".
  List<String> get savingKinds => _limits.requireLimits.onboardingGoalKinds;

  /// Longest goal name the server takes ("Khác").
  int get goalNameMaxLength => _limits.requireLimits.goalNameMaxLength;

  /// Account currency the first run happens in (MOB-P6-005: picked on the
  /// currency question). Until the profile loads, the currency new accounts
  /// start in (server).
  String currency = CurrencyCatalog.current.defaultCode;
  int get digits => CurrencyCatalog.current.digits(currency);

  /// The account currency as far as this run knows: loaded, or the last one
  /// sent. [saveCurrency] sends only a change; a failed send clears it so the
  /// next call sends again.
  String? _sentCurrency = CurrencyCatalog.current.defaultCode;

  /// Saves are not awaited by the screens; they go out one after another so
  /// a later pick never lands before an earlier one.
  Future<void> _queue = Future.value();

  Future<Either<AuthFailure, Unit>> _send(OnboardingAnswers answers) {
    final done = _queue.then((_) => _profile.saveOnboarding(answers));
    _queue = done.then((_) {}, onError: (_) {});
    return done;
  }

  /// Currencies offered, in the server's order.
  List<CurrencyInfo> get currencies => CurrencyCatalog.current.items;

  /// The income question is asked only when [currency] has bands.
  bool get hasIncomeQuestion => incomeBands.isNotEmpty;

  final List<OnboardingGoal> goals = [];

  /// Picked band; null with nothing picked or with [incomeNotShared].
  DeclaredIncome? income;

  /// "Không muốn chia sẻ" is picked.
  bool incomeNotShared = false;

  String? savingKind;

  /// Name typed for "Khác".
  String customName = '';
  BigInt _targetMinor = BigInt.zero;

  /// `YYYY-MM-DD`; null until picked.
  String? savingDate;

  /// Loads the profile currency; keeps the default when it cannot.
  Future<void> load() async {
    final loaded = await _profile.load();
    loaded.fold(
      (_) {},
      (profile) => currency = _sentCurrency = profile.currency,
    );
    notifyListeners();
  }

  // Question 1 ---------------------------------------------------------------

  bool canPickGoal(OnboardingGoal goal) =>
      goals.contains(goal) || goals.length < maxGoals;

  void toggleGoal(OnboardingGoal goal) {
    if (goals.contains(goal)) {
      goals.remove(goal);
    } else if (goals.length < maxGoals) {
      goals.add(goal);
    }
    notifyListeners();
  }

  Future<void> saveGoals() async {
    if (goals.isEmpty) return;
    // Saved in the board's order, whatever the tap order was.
    final ordered = [
      for (final goal in OnboardingGoal.values)
        if (goals.contains(goal)) goal,
    ];
    await _send(OnboardingAnswers(goals: ordered));
  }

  // Currency question --------------------------------------------------------

  /// A band and an amount picked in another currency do not carry over.
  void pickCurrency(String code) {
    if (code == currency) return;
    currency = code;
    income = null;
    incomeNotShared = false;
    _targetMinor = BigInt.zero;
    notifyListeners();
  }

  /// "Để sau" keeps the currency the account already has.
  void skipCurrency() => pickCurrency(_sentCurrency ?? currency);

  /// Also called when setup ends, so a failed send is tried once more.
  Future<void> saveCurrency() async {
    final code = currency;
    if (code == _sentCurrency) return;
    _sentCurrency = code;
    final saved = await _send(OnboardingAnswers(currencyCode: code));
    if (saved.isLeft() && _sentCurrency == code) _sentCurrency = null;
  }

  // Income question ----------------------------------------------------------

  void pickIncome(DeclaredIncome band) {
    income = band;
    incomeNotShared = false;
    notifyListeners();
  }

  void pickNotShared() {
    income = null;
    incomeNotShared = true;
    notifyListeners();
  }

  /// Saves the picked band; "Không muốn chia sẻ" and nothing picked send
  /// nothing.
  Future<void> saveIncome() async {
    final band = income;
    if (band == null) return;
    // The currency goes too: saves are not awaited, so the band must not
    // depend on the currency save landing first.
    final code = currency;
    final saved = await _send(
      OnboardingAnswers(currencyCode: code, declaredIncome: band),
    );
    if (saved.isRight()) _sentCurrency = code;
  }

  /// "Để sau" on the income question drops the pick.
  void clearIncome() {
    income = null;
    incomeNotShared = false;
    notifyListeners();
  }

  // Saving goal question -----------------------------------------------------

  BigInt get targetMinor => _targetMinor;

  DateTime get _today => today ?? DateTime.now();

  /// Earliest date the picker allows: tomorrow.
  DateTime get firstDate {
    final now = _today;
    return DateTime(now.year, now.month, now.day + 1);
  }

  bool get isCustom => savingKind == 'custom';

  void pickKind(String kind) {
    savingKind = savingKind == kind ? null : kind;
    notifyListeners();
  }

  void setCustomName(String value) {
    customName = value;
    notifyListeners();
  }

  /// From the "Số tiền" field, already in minor units; null = empty.
  void setTargetMinor(BigInt? value) {
    final next = value != null && value > BigInt.zero ? value : BigInt.zero;
    if (next == _targetMinor) return;
    _targetMinor = next;
    notifyListeners();
  }

  /// [day] is `YYYY-MM-DD` from the calendar sheet; null clears it.
  void pickDate(String? day) {
    savingDate = day;
    notifyListeners();
  }

  /// A goal is kept only with a kind, an amount, a date and, for "Khác", a
  /// name.
  bool get savingReady =>
      savingKind != null &&
      targetMinor > BigInt.zero &&
      savingDate != null &&
      (!isCustom || customName.trim().isNotEmpty);

  /// Keeps the goal until a wallet exists (wallets are added in the app).
  /// [kindLabel] is the kind's label in the user's language, the name of any
  /// kind but "Khác".
  Future<void> keepSavingGoal(String kindLabel) async {
    if (!savingReady) return;
    await _pending.keep(
      clientId: newSyncOpId(),
      kind: savingKind!,
      name: isCustom ? customName.trim() : kindLabel,
      currency: currency,
      targetMinor: targetMinor,
      targetDate: savingDate!,
    );
  }

  /// Skipping the saving goal question forgets the goal.
  void clearSaving() {
    savingKind = null;
    customName = '';
    _targetMinor = BigInt.zero;
    savingDate = null;
    notifyListeners();
  }
}
