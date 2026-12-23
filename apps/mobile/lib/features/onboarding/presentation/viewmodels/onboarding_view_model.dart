import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/money/currency_catalog.dart';
import '../../../../core/time/device_time_zone.dart';
import '../../../auth/domain/auth_repository.dart';
import '../../../budgets/domain/budget.dart';
import '../../../budgets/domain/budget_use_cases.dart';
import '../../../profile/domain/profile_use_cases.dart';
import '../../../server_config/domain/app_limits.dart';
import '../../domain/local_currency.dart';
import '../../domain/onboarding_answers.dart';

/// Choices on the two first-run screens (MOB-P6-017): what the app is for,
/// then the account currency with the monthly budget. Purposes and currency
/// are saved best effort and never hold anyone on a screen; only "Tiếp tục"
/// with a budget waits, so the person knows the budget is there.
class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel(
    this._profile,
    this._budgets, {
    required this._limits,
    this._timeZone = const SystemTimeZone(),
    this._region,
  });

  final ProfileUseCases _profile;
  final BudgetUseCases _budgets;
  final AppLimitsSource _limits;
  final DeviceTimeZone _timeZone;

  /// Region set on the phone ("VN").
  final String? _region;

  /// Saves go out one after another so a later pick never lands before an
  /// earlier one.
  Future<void> _queue = Future.value();

  Future<Either<AuthFailure, Unit>> _send(OnboardingAnswers answers) {
    final done = _queue.then((_) => _profile.saveOnboarding(answers));
    _queue = done.then((_) {}, onError: (_) {});
    return done;
  }

  /// Loads the account currency; a new account gets the one of the place the
  /// phone is in.
  Future<void> load() async {
    final (loaded, zone) = await (_profile.load(), _timeZone.current()).wait;
    final catalog = CurrencyCatalog.current;
    var next = catalog.defaultCode;
    loaded.fold((_) {}, (p) => next = _sentCurrency = p.currency);
    if (_currencyPicked) return;
    currency = next == catalog.defaultCode
        ? localCurrency(catalog, timeZone: zone, region: _region)
        : next;
    notifyListeners();
  }

  // Purposes -----------------------------------------------------------------

  final List<OnboardingGoal> goals = [];
  List<OnboardingGoal> _sentGoals = const [];

  bool canPickGoal(OnboardingGoal goal) =>
      goals.contains(goal) ||
      goals.length < _limits.requireLimits.onboardingMaxGoals;

  void toggleGoal(OnboardingGoal goal) {
    if (goals.contains(goal)) {
      goals.remove(goal);
    } else if (canPickGoal(goal)) {
      goals.add(goal);
    }
    notifyListeners();
  }

  Future<void> saveGoals() async {
    // Saved in the board's order, whatever the tap order was.
    final ordered = [
      for (final goal in OnboardingGoal.values)
        if (goals.contains(goal)) goal,
    ];
    if (listEquals(ordered, _sentGoals)) return;
    _sentGoals = ordered;
    await _send(OnboardingAnswers(goals: ordered));
  }

  // Currency -----------------------------------------------------------------

  /// Currency of the budget and of the account.
  String currency = CurrencyCatalog.current.defaultCode;
  int get digits => CurrencyCatalog.current.digits(currency);
  bool _currencyPicked = false;

  /// Currencies offered, in the server's order.
  List<CurrencyInfo> get currencies => CurrencyCatalog.current.items;

  /// The account currency as far as this run knows: loaded, or the last one
  /// sent. A failed send clears it so the next call sends again.
  String? _sentCurrency = CurrencyCatalog.current.defaultCode;
  Future<bool> _currencySave = Future.value(true);

  /// An amount typed in another currency does not carry over.
  void pickCurrency(String code) {
    _currencyPicked = true;
    if (code == currency) return;
    currency = code;
    budgetMinor = null;
    notifyListeners();
  }

  /// False when the account does not have [currency]. Also called when setup
  /// ends, so a failed send is tried once more.
  Future<bool> saveCurrency() {
    final code = currency;
    if (code == _sentCurrency) return _currencySave;
    _sentCurrency = code;
    return _currencySave = _send(OnboardingAnswers(currencyCode: code))
        .then((saved) {
          if (saved.isLeft() && _sentCurrency == code) _sentCurrency = null;
          return saved.isRight();
        });
  }

  // Monthly budget -----------------------------------------------------------

  /// Null while the field is empty.
  BigInt? budgetMinor;
  bool saving = false;

  /// Server `onboarding.budgetOptions…`; empty on an older server.
  List<BigInt> get quickAmounts =>
      _limits.requireLimits.budgetOptionsFor(currency);

  bool get canSaveBudget =>
      !saving && budgetMinor != null && budgetMinor! > BigInt.zero;

  void setBudget(BigInt? value) {
    if (value == budgetMinor) return;
    budgetMinor = value;
    notifyListeners();
  }

  /// Saves the currency, then the budget: the server keeps a budget in the
  /// account currency of that moment. False when either could not be saved.
  Future<bool> saveBudget() async {
    if (!canSaveBudget) return false;
    final limit = budgetMinor!;
    saving = true;
    notifyListeners();
    final saved = await saveCurrency() && await _putBudget(limit);
    saving = false;
    notifyListeners();
    return saved;
  }

  Future<bool> _putBudget(BigInt limit) async {
    final first = await _budgets.put(_draft(limit));
    final conflict = first.fold(
      (failure) => failure.code == AuthError.conflict,
      (_) => false,
    );
    if (!conflict) return first.isRight();
    // The reply to an earlier try was lost: replace what it created.
    final current = await _budgets.current();
    final version = current.fold((_) => null, (c) => c.budget?.version);
    if (version == null) return false;
    return (await _budgets.put(_draft(limit, version: version))).isRight();
  }

  BudgetDraft _draft(BigInt limit, {int? version}) => BudgetDraft(
    limitMinor: limit,
    alertThresholds: _limits.requireLimits.budgetDefaultThresholds,
    categories: const [],
    version: version,
  );

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
